import SwiftUI

/// Kerstballen en glinstering voor de dennengroene strip-achtergrond.
struct ChristmasOrnamentPatternView: View {

    private struct Ornament {
        let x, y, size: CGFloat
        let color: Color
    }

    private let ornaments: [Ornament] = [
        Ornament(x: 0.14, y: 0.06, size: 26, color: Color(hex: "#C8102E")),
        Ornament(x: 0.82, y: 0.10, size: 22, color: Color(hex: "#D4AF37")),
        Ornament(x: 0.34, y: 0.22, size: 18, color: Color(hex: "#F3E8C8")),
        Ornament(x: 0.68, y: 0.30, size: 28, color: Color(hex: "#C8102E")),
        Ornament(x: 0.10, y: 0.44, size: 20, color: Color(hex: "#D4AF37")),
        Ornament(x: 0.90, y: 0.52, size: 24, color: Color(hex: "#C8102E")),
        Ornament(x: 0.24, y: 0.64, size: 22, color: Color(hex: "#F3E8C8")),
        Ornament(x: 0.58, y: 0.72, size: 18, color: Color(hex: "#D4AF37")),
        Ornament(x: 0.84, y: 0.86, size: 26, color: Color(hex: "#C8102E")),
        Ornament(x: 0.16, y: 0.92, size: 20, color: Color(hex: "#D4AF37"))
    ]

    private let sparklePoints: [(x: CGFloat, y: CGFloat)] = [
        (x: 0.22, y: 0.16),
        (x: 0.52, y: 0.40),
        (x: 0.78, y: 0.62),
        (x: 0.38, y: 0.82),
        (x: 0.92, y: 0.28)
    ]

    var body: some View {
        Canvas { context, size in
            for ornament in ornaments {
                let diameter = min(ornament.size, size.width * 0.09)
                let rect = CGRect(
                    x: ornament.x * size.width - diameter / 2,
                    y: ornament.y * size.height - diameter / 2,
                    width: diameter,
                    height: diameter
                )
                context.fill(Ellipse().path(in: rect), with: .color(ornament.color))

                // Glans linksboven op de bal
                let shine = CGRect(
                    x: rect.minX + diameter * 0.20,
                    y: rect.minY + diameter * 0.16,
                    width: diameter * 0.26,
                    height: diameter * 0.26
                )
                context.fill(Ellipse().path(in: shine), with: .color(.white.opacity(0.5)))

                // Gouden ophangcapje
                let cap = CGRect(
                    x: rect.midX - diameter * 0.12,
                    y: rect.minY - diameter * 0.12,
                    width: diameter * 0.24,
                    height: diameter * 0.20
                )
                context.fill(
                    RoundedRectangle(cornerRadius: 2).path(in: cap),
                    with: .color(Color(hex: "#D4AF37"))
                )
            }

            for point in sparklePoints {
                let text = Text("✨").font(.system(size: min(size.width * 0.045, 18)))
                context.draw(
                    text,
                    at: CGPoint(x: point.x * size.width, y: point.y * size.height)
                )
            }
        }
        .allowsHitTesting(false)
    }
}

/// Diagonale rode strepen voor de zuurstok-achtergrond.
struct CandyStripePatternView: View {
    var body: some View {
        Canvas { context, size in
            let stripeWidth = max(size.width * 0.055, 14)
            let gap = stripeWidth * 2.1
            let color = Color(hex: "#C8102E").opacity(0.85)

            var x = -size.height
            while x < size.width + size.height {
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x + stripeWidth, y: 0))
                path.addLine(to: CGPoint(x: x + stripeWidth + size.height, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: size.height))
                path.closeSubpath()

                context.fill(path, with: .color(color))
                x += gap
            }
        }
        .allowsHitTesting(false)
    }
}
