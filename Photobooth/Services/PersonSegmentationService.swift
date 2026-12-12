import CoreImage
import UIKit
import Vision

/// Voert persoon-segmentatie uit op foto's en cachet de maskers.
/// Maskers worden als CGImage bewaard zodat ze thread-safe zijn en
/// herbruikt kunnen worden bij het wisselen van achtergrondstijl.
final class PersonSegmentationService {
    private var maskCache: [Int: CGImage] = [:]
    private let ciContext = CIContext()

    /// Retourneert het masker voor een foto. Gebruikt cache indien beschikbaar,
    /// anders wordt Vision-segmentatie uitgevoerd.
    func computeMask(for image: UIImage, index: Int) async -> CGImage? {
        if let cached = maskCache[index] {
            return cached
        }

        guard let cgImage = image.cgImage else { return nil }

        return await Task.detached(priority: .utility) { [weak self] in
            guard let self else { return nil }

            let request = VNGeneratePersonSegmentationRequest()
            request.qualityLevel = .accurate
            request.outputPixelFormat = kCVPixelFormatType_OneComponent8

            // Nieuwe handler per aanroep: VNSequenceRequestHandler is niet
            // thread-safe en warmMasks draait meerdere aanroepen parallel.
            let handler = VNSequenceRequestHandler()

            do {
                try handler.perform([request], on: cgImage)
            } catch {
                return nil
            }

            guard let result = request.results?.first,
                  result.confidence > 0.1
            else {
                return nil
            }

            let pixelBuffer = result.pixelBuffer

            let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
            let mask = self.ciContext.createCGImage(ciImage, from: ciImage.extent)

            if let mask {
                await MainActor.run { [weak self] in
                    self?.maskCache[index] = mask
                }
            }

            return mask
        }.value
    }

    /// Controleert of er al een masker in de cache zit.
    func cachedMask(for index: Int) -> CGImage? {
        maskCache[index]
    }

    /// Rekent vooraf maskers uit voor alle foto's (parallel).
    func warmMasks(for photos: [UIImage]) async {
        await withTaskGroup(of: (Int, CGImage?).self) { group in
            for (index, photo) in photos.enumerated() {
                group.addTask {
                    let mask = await self.computeMask(for: photo, index: index)
                    return (index, mask)
                }
            }
            // TaskGroup verwerkt resultaten, maar caching gebeurt al in computeMask
            for await _ in group {}
        }
    }

    /// Verwijdert alle gecachete maskers.
    func clearCache() {
        maskCache.removeAll()
    }
}
