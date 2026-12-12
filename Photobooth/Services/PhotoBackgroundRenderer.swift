import SwiftUI

/// Rendert feestelijke achtergrondweergaven naar UIImage via ImageRenderer.
/// Cachet resultaten per stijl en formaat zodat wisselen tussen achtergronden
/// geen herhaald renderwerk vereist.
final class PhotoBackgroundRenderer {
    private var cache: [String: UIImage] = [:]
    private let templateRenderer = TemplateRenderer()

    /// Genereert (of retourneert uit cache) een achtergrondafbeelding voor
    /// de opgegeven stijl op het gevraagde formaat.
    @MainActor
    func backgroundImage(for style: PhotoBackgroundStyle, size: CGSize) -> UIImage {
        let key = cacheKey(for: style, size: size)
        if let cached = cache[key] {
            return cached
        }

        let image = templateRenderer.render(
            PhotoBackgroundView(style: style),
            size: size
        )
        cache[key] = image
        return image
    }

    /// Genereert vooraf achtergronden voor alle opgegeven formaten,
    /// zodat ze direct beschikbaar zijn tijdens compositing.
    @MainActor
    func prewarmBackgrounds(for style: PhotoBackgroundStyle, sizes: [CGSize]) {
        for size in sizes {
            _ = backgroundImage(for: style, size: size)
        }
    }

    /// Verwijdert alle gecachete achtergrondafbeeldingen.
    func clearCache() {
        cache.removeAll()
    }

    private func cacheKey(for style: PhotoBackgroundStyle, size: CGSize) -> String {
        "\(style.rawValue)_\(Int(size.width))x\(Int(size.height))"
    }
}
