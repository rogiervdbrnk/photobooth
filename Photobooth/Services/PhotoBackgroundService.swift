import CoreImage
import UIKit

/// Componeert een persoon op een feestelijke achtergrond met behulp van
/// een persoon-segmentatiemasker en Core Image.
final class PhotoBackgroundService {
    private let context = CIContext()

    /// Combineert de persoon van de originele foto met een nieuwe achtergrond.
    /// Werkt in de raw-pixelruimte — oriëntatie wordt bewaard via de
    /// geretourneerde UIImage, consistent met PhotoFilterService.
    /// Retourneert `nil` bij een renderingfout; de caller valt dan terug op de originele foto.
    func composite(person image: UIImage, mask: CGImage, background: UIImage) -> UIImage? {
        guard let person = CIImage(image: image) else { return nil }
        guard let bgInput = CIImage(image: background) else { return nil }

        let personExtent = person.extent

        // Schaal masker naar de extent van de persoonsafbeelding
        let maskImage = CIImage(cgImage: mask).transformed(
            by: CGAffineTransform(
                scaleX: personExtent.width / CGFloat(mask.width),
                y: personExtent.height / CGFloat(mask.height)
            )
        )

        // Schaal achtergrond naar dezelfde extent
        let bgExtent = bgInput.extent
        let scaledBackground = bgInput.transformed(
            by: CGAffineTransform(
                scaleX: personExtent.width / bgExtent.width,
                y: personExtent.height / bgExtent.height
            )
        )

        // Blend: persoon (input) over achtergrond (background) via masker
        let blend = CIFilter.blendWithMask()
        blend.inputImage = person
        blend.backgroundImage = scaledBackground
        blend.maskImage = maskImage

        guard let output = blend.outputImage,
              let cgResult = context.createCGImage(output, from: personExtent)
        else { return nil }

        return UIImage(cgImage: cgResult, scale: image.scale, orientation: image.imageOrientation)
    }
}
