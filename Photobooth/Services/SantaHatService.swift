import UIKit
import Vision

/// Eén gedetecteerd gezicht, uitgedrukt in top-left pixelcoördinaten
/// van de (genormaliseerde) afbeelding.
struct DetectedFace {
    let boundingBox: CGRect
    let roll: CGFloat
}

/// Detecteert gezichten en stempelt een getekende kerstmuts op elke foto.
final class SantaHatService {

    /// Detecteert gezichten in een `.up`-georiënteerde afbeelding.
    func detectFaces(in image: UIImage) async -> [DetectedFace] {
        guard let cgImage = image.cgImage else { return [] }

        return await Task.detached(priority: .utility) {
            let request = VNDetectFaceRectanglesRequest()
            // Nieuwe handler per aanroep: VNSequenceRequestHandler is niet thread-safe.
            let handler = VNSequenceRequestHandler()

            do {
                try handler.perform([request], on: cgImage)
            } catch {
                return []
            }

            let width = CGFloat(cgImage.width)
            let height = CGFloat(cgImage.height)

            return (request.results ?? []).compactMap { observation in
                let box = observation.boundingBox
                guard box.width > 0.03, box.height > 0.03 else { return nil }

                // Vision gebruikt genormaliseerde bottom-left coördinaten;
                // UIKit tekent van linksboven.
                let rect = CGRect(
                    x: box.origin.x * width,
                    y: (1 - box.origin.y - box.height) * height,
                    width: box.width * width,
                    height: box.height * height
                )

                // Rol omdraaien voor top-down tekenen en begrenzen zodat
                // profielfoto's geen absurde hoek krijgen.
                let roll = CGFloat(truncating: observation.roll ?? 0)
                let clampedRoll = max(-0.5, min(0.5, -roll))

                return DetectedFace(boundingBox: rect, roll: clampedRoll)
            }
        }.value
    }

    /// Retourneert de foto met een kerstmuts boven elk gedetecteerd gezicht.
    /// Geen gezichten of een tekenfout: de foto blijft ongewijzigd.
    func stampHats(on image: UIImage, faces: [DetectedFace]) -> UIImage {
        guard !faces.isEmpty else { return image }

        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = image.scale
        format.opaque = true

        return UIGraphicsImageRenderer(size: image.size, format: format).image { context in
            image.draw(at: .zero)

            for face in faces {
                // Vision werkt in pixels; UIKit tekent in punten.
                let scale = image.scale
                let rect = CGRect(
                    x: face.boundingBox.minX / scale,
                    y: face.boundingBox.minY / scale,
                    width: face.boundingBox.width / scale,
                    height: face.boundingBox.height / scale
                )
                drawHat(for: rect, roll: face.roll, in: context.cgContext)
            }
        }
    }

    // MARK: - Tekenwerk

    private func drawHat(for faceRect: CGRect, roll: CGFloat, in context: CGContext) {
        let width = faceRect.width
        let height = faceRect.height
        guard width > 0, height > 0 else { return }

        // Ruim bemeten: de muts moet duidelijk groter zijn dan het gezicht.
        let hatWidth = width * 1.5
        let hatHeight = height * 1.15

        context.saveGState()
        defer { context.restoreGState() }

        // Iets boven de bovenkant van het gezicht, zodat de rand op het
        // haar rust in plaats van over het voorhoofd te vallen.
        context.translateBy(x: faceRect.midX, y: faceRect.minY - height * 0.05)
        context.rotate(by: roll)

        // Witte bontrand
        let brimHeight = height * 0.2
        let brimRect = CGRect(
            x: -hatWidth / 2,
            y: -brimHeight * 0.7,
            width: hatWidth,
            height: brimHeight
        )
        let brim = UIBezierPath(
            roundedRect: brimRect,
            cornerRadius: brimHeight / 2
        )
        UIColor.white.setFill()
        brim.fill()

        // Rode muts, met een naar rechts vallende punt
        let cone = UIBezierPath()
        cone.move(to: CGPoint(x: -hatWidth * 0.46, y: brimRect.minY + brimHeight * 0.4))
        cone.addQuadCurve(
            to: CGPoint(x: hatWidth * 0.20, y: -hatHeight),
            controlPoint: CGPoint(x: -hatWidth * 0.30, y: -hatHeight * 0.62)
        )
        cone.addQuadCurve(
            to: CGPoint(x: hatWidth * 0.46, y: brimRect.minY + brimHeight * 0.4),
            controlPoint: CGPoint(x: hatWidth * 0.38, y: -hatHeight * 0.35)
        )
        cone.close()
        UIColor(red: 0.78, green: 0.07, blue: 0.18, alpha: 1).setFill()
        cone.fill()

        // Witte pompon aan de punt
        let pomponRadius = hatWidth * 0.16
        let pomponCenter = CGPoint(x: hatWidth * 0.20, y: -hatHeight)
        let pompon = UIBezierPath(
            arcCenter: pomponCenter,
            radius: pomponRadius,
            startAngle: 0,
            endAngle: 2 * .pi,
            clockwise: true
        )
        UIColor.white.setFill()
        pompon.fill()

        // Subtiele schaduw onder de bontrand
        UIColor.black.withAlphaComponent(0.08).setFill()
        UIBezierPath(
            roundedRect: CGRect(
                x: brimRect.minX,
                y: brimRect.maxY,
                width: brimRect.width,
                height: brimRect.height * 0.25
            ),
            cornerRadius: brimRect.height * 0.12
        ).fill()
    }
}
