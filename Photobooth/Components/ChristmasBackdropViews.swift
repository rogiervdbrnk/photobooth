import SwiftUI

/// Besneeuwd winterlandschap met dennenbomen en een sneeuwpop.
struct WinterWonderlandBackground: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#8FC3E8"), Color(hex: "#CDE9F8"), Color(hex: "#F4FBFF")],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Text("🌲")
                    .font(.system(size: width * 0.30))
                    .opacity(0.9)
                    .position(x: width * 0.10, y: height * 0.86)

                Text("🌲")
                    .font(.system(size: width * 0.24))
                    .opacity(0.85)
                    .position(x: width * 0.90, y: height * 0.88)

                SnowyHillsDecorationView()

                Text("⛄️")
                    .font(.system(size: width * 0.22))
                    .position(x: width * 0.20, y: height * 0.70)

                SnowflakePatternView()
                    .opacity(0.55)
            }
        }
    }
}

/// Sfeervolle kerstman-scène met een slinger en cadeautjes.
struct SantaSceneBackground: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#141E3C"), Color(hex: "#33204F"), Color(hex: "#5A2A4A")],
                    startPoint: .top,
                    endPoint: .bottom
                )

                StringLightsRow()
                    .frame(height: height * 0.16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                Text("🎅")
                    .font(.system(size: width * 0.26))
                    .position(x: width * 0.20, y: height * 0.72)

                Text("🎁")
                    .font(.system(size: width * 0.15))
                    .position(x: width * 0.82, y: height * 0.82)

                Text("✨")
                    .font(.system(size: width * 0.07))
                    .opacity(0.8)
                    .position(x: width * 0.72, y: height * 0.30)

                SnowflakePatternView()
                    .opacity(0.45)
            }
        }
    }
}

/// Warme kerstboom-scène met cadeautjes.
struct ChristmasTreeBackground: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#123A2E"), Color(hex: "#1E5A43"), Color(hex: "#2F6B4F")],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Text("🎄")
                    .font(.system(size: width * 0.34))
                    .position(x: width * 0.80, y: height * 0.60)

                Text("🎁")
                    .font(.system(size: width * 0.16))
                    .position(x: width * 0.20, y: height * 0.84)

                Text("⭐️")
                    .font(.system(size: width * 0.10))
                    .opacity(0.9)
                    .position(x: width * 0.30, y: height * 0.24)

                SnowflakePatternView()
                    .opacity(0.4)
            }
        }
    }
}

/// Rij gekleurde kerstlampjes die aan een slinger hangen.
private struct StringLightsRow: View {
    private let bulbColors: [Color] = [
        Color(hex: "#FFD166"),
        Color(hex: "#FF6B6B"),
        Color(hex: "#6BCB77"),
        Color(hex: "#4D96FF")
    ]

    var body: some View {
        Canvas { context, size in
            let wireStart = CGPoint(x: -4, y: size.height * 0.35)
            let wireControl = CGPoint(x: size.width * 0.5, y: size.height * 1.05)
            let wireEnd = CGPoint(x: size.width + 4, y: size.height * 0.35)

            var wire = Path()
            wire.move(to: wireStart)
            wire.addQuadCurve(to: wireEnd, control: wireControl)
            context.stroke(wire, with: .color(.white.opacity(0.25)), lineWidth: 1)

            let bulbSize = max(size.width * 0.035, 5)
            let bulbCount = 9

            for index in 0..<bulbCount {
                let t = CGFloat(index) / CGFloat(bulbCount - 1)
                let point = Self.quadPoint(
                    from: wireStart,
                    control: wireControl,
                    to: wireEnd,
                    t: t
                )
                let rect = CGRect(
                    x: point.x - bulbSize / 2,
                    y: point.y,
                    width: bulbSize,
                    height: bulbSize
                )
                let color = bulbColors[index % bulbColors.count]

                // Zachte gloed achter het lampje
                let glowRect = rect.insetBy(dx: -bulbSize * 0.35, dy: -bulbSize * 0.35)
                context.fill(Ellipse().path(in: glowRect), with: .color(color.opacity(0.25)))
                context.fill(Ellipse().path(in: rect), with: .color(color))
            }
        }
        .allowsHitTesting(false)
    }

    private static func quadPoint(
        from start: CGPoint,
        control: CGPoint,
        to end: CGPoint,
        t: CGFloat
    ) -> CGPoint {
        let oneMinusT = 1 - t
        let x = oneMinusT * oneMinusT * start.x
            + 2 * oneMinusT * t * control.x
            + t * t * end.x
        let y = oneMinusT * oneMinusT * start.y
            + 2 * oneMinusT * t * control.y
            + t * t * end.y
        return CGPoint(x: x, y: y)
    }
}
