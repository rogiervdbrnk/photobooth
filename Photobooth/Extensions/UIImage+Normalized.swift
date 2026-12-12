import UIKit

extension UIImage {
    /// Retourneert een `.up`-georiënteerde kopie van de afbeelding.
    /// Nodig voor consistente Vision- en tekencoördinaten in de
    /// kerstmuts-pipeline: camera-foto's dragen een EXIF-oriëntatie.
    ///
    /// - Parameter maxDimension: optionele bovengrens voor de langste zijde.
    ///   De strip rendert op ~1200 px breed, dus een 12MP-foto verkleinen
    ///   bespaart veel geheugen zonder zichtbaar kwaliteitsverlies.
    func normalizedUpOrientation(maxDimension: CGFloat? = nil) -> UIImage {
        let longEdge = max(size.width, size.height)
        let needsDownscale = maxDimension.map { longEdge > $0 } ?? false

        guard imageOrientation != .up || needsDownscale else { return self }

        var targetSize = size
        if let maxDimension, longEdge > maxDimension {
            let scale = maxDimension / longEdge
            targetSize = CGSize(
                width: (size.width * scale).rounded(),
                height: (size.height * scale).rounded()
            )
        }

        let format = UIGraphicsImageRendererFormat.preferred()
        format.scale = 1
        format.opaque = true

        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
