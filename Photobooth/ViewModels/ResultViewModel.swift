import SwiftUI

@Observable
final class ResultViewModel {

    let session: PhotoboothSession
    var renderedImage: UIImage?
    var editableStripText: String
    var selectedBackgroundStyle: StripBackgroundStyle
    var selectedFilter: PhotoFilterOption
    var selectedPhotoFrameStyle: PhotoFrameStyle
    var selectedPhotoBackgroundStyle: PhotoBackgroundStyle
    var isSantaHatEnabled = false
    var isSaving = false
    var isRenderingPreview = false
    var hasUnsavedChanges = false
    var saveError: String?
    var showShareSheet = false
    var hasSavedToPhotoLibrary = false
    var showSaveConfirmation = false
    var shareURL: URL?
    var isPreparingShare = false

    var onDiscard: (() -> Void)?

    /// Foto's na eventuele achtergrond-compositing en kerstmutsen.
    private var renderedPhotos: [UIImage]?
    private var normalizedPhotoCache: [UIImage]?
    private var faceCacheByPhoto: [[DetectedFace]]?
    private var renderGeneration = 0

    private let photoLibraryService = PhotoLibraryService()
    private let templateRenderer = TemplateRenderer()
    private let segmentationService = PersonSegmentationService()
    private let backgroundRenderer = PhotoBackgroundRenderer()
    private let photoBackgroundService = PhotoBackgroundService()
    private let santaHatService = SantaHatService()
    private var renderTask: Task<Void, Never>?
    private var saveConfirmationTask: Task<Void, Never>?
    private var hasRenderedInitialPreview = false

    /// True zodra een van de lagen een kerstthema gebruikt.
    var isChristmasThemeActive: Bool {
        selectedBackgroundStyle.isChristmas
            || selectedPhotoFrameStyle.isChristmas
            || selectedPhotoBackgroundStyle.isChristmas
            || isSantaHatEnabled
    }

    init(session: PhotoboothSession) {
        self.session = session
        self.editableStripText = session.stripText
        self.selectedBackgroundStyle = session.stripBackgroundStyle
        self.selectedFilter = session.photoFilter
        self.selectedPhotoFrameStyle = session.photoFrameStyle
        self.selectedPhotoBackgroundStyle = session.photoBackgroundStyle
    }

    @MainActor
    func onAppear() {
        guard !hasRenderedInitialPreview else { return }
        syncDraftToSession()
        renderTemplate()
        hasRenderedInitialPreview = true

        Task { @MainActor in
            // Maskers horen bij de genormaliseerde foto's die de
            // compositing-pipeline gebruikt, niet bij de rauwe capture.
            let photos = await normalizedPhotos()
            await segmentationService.warmMasks(for: photos)
        }
    }

    @MainActor
    private func renderTemplate() {
        isRenderingPreview = true
        let size = CGSize(width: 400, height: templateHeight)
        let view = AnyView(templateView)
        renderedImage = templateRenderer.render(view, size: size)
        isRenderingPreview = false
    }

    /// Selecteert de juiste templateview op basis van de sessieconfiguratie.
    @ViewBuilder
    private var templateView: some View {
        let displayPhotos = renderedPhotos ?? session.capturedPhotos

        switch session.configuration {
        case .one:
            OneShotTemplateView(
                photos: displayPhotos,
                stripText: session.stripText,
                stripBackgroundStyle: session.stripBackgroundStyle,
                photoFilter: session.photoFilter,
                photoFrameStyle: session.photoFrameStyle
            )
        case .two:
            TwoShotTemplateView(
                photos: displayPhotos,
                stripText: session.stripText,
                stripBackgroundStyle: session.stripBackgroundStyle,
                photoFilter: session.photoFilter,
                photoFrameStyle: session.photoFrameStyle
            )
        case .three:
            ThreeShotTemplateView(
                photos: displayPhotos,
                stripText: session.stripText,
                stripBackgroundStyle: session.stripBackgroundStyle,
                photoFilter: session.photoFilter,
                photoFrameStyle: session.photoFrameStyle
            )
        }
    }

    private var templateHeight: CGFloat {
        switch session.configuration {
        case .one:   return 560
        case .two:   return 900
        case .three: return 1240
        }
    }

    private func slotSizesForCurrentTemplate() -> [CGSize] {
        switch session.configuration {
        case .one:   return [CGSize(width: 368, height: 412)]
        case .two:   return [CGSize(width: 368, height: 368), CGSize(width: 368, height: 368)]
        case .three: return [CGSize(width: 368, height: 353), CGSize(width: 368, height: 353), CGSize(width: 368, height: 353)]
        }
    }

    private func compositePhotos(_ photos: [UIImage], with style: PhotoBackgroundStyle, slotSizes: [CGSize]) async -> [UIImage] {
        var result: [UIImage] = []
        result.reserveCapacity(photos.count)

        for (index, photo) in photos.enumerated() {
            let slotSize = slotSizes[min(index, slotSizes.count - 1)]

            guard let mask = await segmentationService.computeMask(for: photo, index: index) else {
                result.append(photo)
                continue
            }

            let bgImage = await MainActor.run {
                backgroundRenderer.backgroundImage(for: style, size: slotSize)
            }

            if let composited = photoBackgroundService.composite(person: photo, mask: mask, background: bgImage) {
                result.append(composited)
            } else {
                result.append(photo)
            }
        }
        return result
    }

    // MARK: - Verwerkte foto's (achtergrond + kerstmutsen)

    /// Genormaliseerde (`.up`) foto's, één keer berekend per sessie.
    @MainActor
    private func normalizedPhotos() async -> [UIImage] {
        if let normalizedPhotoCache {
            return normalizedPhotoCache
        }

        let photos = session.capturedPhotos
        let normalized = await Task.detached(priority: .userInitiated) {
            photos.map { $0.normalizedUpOrientation(maxDimension: 2048) }
        }.value

        normalizedPhotoCache = normalized
        return normalized
    }

    /// Gedetecteerde gezichten per foto, gecachet over toggles heen.
    @MainActor
    private func detectedFaces(for photos: [UIImage]) async -> [[DetectedFace]] {
        if let faceCacheByPhoto {
            return faceCacheByPhoto
        }

        var result: [[DetectedFace]] = []
        result.reserveCapacity(photos.count)

        for photo in photos {
            result.append(await santaHatService.detectFaces(in: photo))
        }

        faceCacheByPhoto = result
        return result
    }

    /// Herberekent de foto's voor de strip op basis van de gekozen
    /// achtergrond en de kerstmuts-toggle. Een generatieteller voorkomt
    /// dat een oudere, trage run een nieuwere keuze overschrijft.
    @MainActor
    private func refreshRenderedPhotos() {
        renderGeneration += 1
        let generation = renderGeneration
        let style = selectedPhotoBackgroundStyle
        let hatsEnabled = isSantaHatEnabled
        let slotSizes = slotSizesForCurrentTemplate()

        Task { @MainActor in
            let photos = await normalizedPhotos()
            var result = photos

            if style != .none {
                result = await compositePhotos(result, with: style, slotSizes: slotSizes)
            }

            if hatsEnabled {
                let faces = await detectedFaces(for: photos)
                let composited = result
                result = await Task.detached(priority: .userInitiated) {
                    let hatService = SantaHatService()
                    return zip(composited, faces).map { pair in
                        hatService.stampHats(on: pair.0, faces: pair.1)
                    }
                }.value
            }

            guard generation == renderGeneration else { return }
            renderedPhotos = result
            rerenderPreview(debounceMilliseconds: 100)
        }
    }

    @MainActor
    func updateStripText(_ text: String) {
        editableStripText = text
        applyDraftChange(debounceMilliseconds: 1000)
    }

    @MainActor
    func selectBackgroundStyle(_ style: StripBackgroundStyle) {
        guard selectedBackgroundStyle != style else { return }
        selectedBackgroundStyle = style
        applyDraftChange()
    }

    @MainActor
    func selectFilter(_ filter: PhotoFilterOption) {
        guard selectedFilter != filter else { return }
        selectedFilter = filter
        applyDraftChange()
    }

    @MainActor
    func selectPhotoFrameStyle(_ style: PhotoFrameStyle) {
        guard selectedPhotoFrameStyle != style else { return }
        selectedPhotoFrameStyle = style
        applyDraftChange()
    }

    @MainActor
    func selectPhotoBackgroundStyle(_ style: PhotoBackgroundStyle) {
        guard selectedPhotoBackgroundStyle != style else { return }
        selectedPhotoBackgroundStyle = style
        syncDraftToSession()
        hasUnsavedChanges = true
        hasSavedToPhotoLibrary = false
        showSaveConfirmation = false
        saveConfirmationTask?.cancel()

        if style == .none && !isSantaHatEnabled {
            renderGeneration += 1
            renderedPhotos = nil
            rerenderPreview(debounceMilliseconds: 100)
            return
        }

        if style != .none {
            let sizes = slotSizesForCurrentTemplate()
            backgroundRenderer.prewarmBackgrounds(for: style, sizes: sizes)
        }

        refreshRenderedPhotos()
    }

    /// Schakelt een getekende kerstmuts boven elk gedetecteerd gezicht.
    @MainActor
    func toggleSantaHats() {
        isSantaHatEnabled.toggle()
        hasUnsavedChanges = true
        hasSavedToPhotoLibrary = false
        showSaveConfirmation = false
        saveConfirmationTask?.cancel()

        if !isSantaHatEnabled && selectedPhotoBackgroundStyle == .none {
            renderGeneration += 1
            renderedPhotos = nil
            rerenderPreview(debounceMilliseconds: 100)
            return
        }

        refreshRenderedPhotos()
    }

    /// Past een kersttekst-preset toe met een korte preview-debounce.
    @MainActor
    func applyPresetText(_ text: String) {
        editableStripText = text
        applyDraftChange(debounceMilliseconds: 100)
    }

    @MainActor
    func saveCurrentPreview() {
        Task {
            await saveRenderedImage()
        }
    }

    @MainActor
    private func applyDraftChange(debounceMilliseconds: UInt64 = 100) {
        syncDraftToSession()
        hasUnsavedChanges = true
        hasSavedToPhotoLibrary = false
        showSaveConfirmation = false
        saveConfirmationTask?.cancel()
        rerenderPreview(debounceMilliseconds: debounceMilliseconds)
    }

    @MainActor
    private func syncDraftToSession() {
        session.stripText = editableStripText
        session.stripBackgroundStyle = selectedBackgroundStyle
        session.photoFilter = selectedFilter
        session.photoFrameStyle = selectedPhotoFrameStyle
        session.photoBackgroundStyle = selectedPhotoBackgroundStyle
    }

    @MainActor
    private func rerenderPreview(debounceMilliseconds: UInt64) {
        renderTask?.cancel()
        isRenderingPreview = true

        renderTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(debounceMilliseconds))
            guard !Task.isCancelled else { return }
            renderedImage = nil
            renderTemplate()
        }
    }

    @MainActor
    private func saveRenderedImage() async {
        guard let image = renderedImage else { return }
        isSaving = true
        saveError = nil
        do {
            try await photoLibraryService.save(image)
            hasSavedToPhotoLibrary = true
            hasUnsavedChanges = false
            showSaveConfirmation = true
            saveConfirmationTask?.cancel()
            saveConfirmationTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                showSaveConfirmation = false
            }
        } catch {
            saveError = error.localizedDescription
            showSaveConfirmation = false
        }
        isSaving = false
    }

    func share() {
        guard let image = renderedImage, !isRenderingPreview else { return }
        isPreparingShare = true
        Task { @MainActor in
            // Yield enough frames for SwiftUI to render the spinner
            // before UIActivityViewController blocks the main thread.
            try? await Task.sleep(for: .milliseconds(150))

            let url = await Task.detached(priority: .userInitiated) {
                let url = FileManager.default.temporaryDirectory
                    .appendingPathComponent("fotostrip.jpg")
                if let data = image.jpegData(compressionQuality: 0.95) {
                    try? data.write(to: url)
                }
                return url
            }.value

            self.shareURL = url
            self.showShareSheet = true
            // isPreparingShare stays true while the sheet is presenting;
            // reset it once the sheet is dismissed.
        }
    }

    func onShareDismissed() {
        isPreparingShare = false
    }

    func discard() {
        segmentationService.clearCache()
        backgroundRenderer.clearCache()
        renderGeneration += 1
        normalizedPhotoCache = nil
        faceCacheByPhoto = nil
        renderedPhotos = nil
        onDiscard?()
    }
}
