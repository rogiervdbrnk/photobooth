import SwiftUI

/// Statisch sneeuwpatroon voor kerst-achtergronden. Alle posities zijn
/// relatief, zodat het patroon zowel in kleine previewkaarten als op de
/// volledige strip klopt.
struct SnowflakePatternView: View {

    private struct SnowDot {
        let x, y, size, opacity: CGFloat
    }

    private struct EmojiFlake {
        let x, y, size: CGFloat
    }

    private let dots: [SnowDot] = (0..<42).map { _ in
        SnowDot(
            x: .random(in: 0...1),
            y: .random(in: 0...1),
            size: .random(in: 2...6),
            opacity: .random(in: 0.25...0.7)
        )
    }

    private let emojiFlakes: [EmojiFlake] = [
        EmojiFlake(x: 0.12, y: 0.10, size: 22),
        EmojiFlake(x: 0.84, y: 0.18, size: 26),
        EmojiFlake(x: 0.22, y: 0.42, size: 18),
        EmojiFlake(x: 0.74, y: 0.55, size: 20),
        EmojiFlake(x: 0.08, y: 0.72, size: 24),
        EmojiFlake(x: 0.88, y: 0.84, size: 18)
    ]

    var body: some View {
        Canvas { context, size in
            for dot in dots {
                let rect = CGRect(
                    x: dot.x * size.width,
                    y: dot.y * size.height,
                    width: dot.size,
                    height: dot.size
                )
                context.fill(
                    Ellipse().path(in: rect),
                    with: .color(.white.opacity(dot.opacity))
                )
            }

            for flake in emojiFlakes {
                let text = Text("❄️").font(.system(size: flake.size))
                context.draw(
                    text,
                    at: CGPoint(x: flake.x * size.width, y: flake.y * size.height)
                )
            }
        }
        .allowsHitTesting(false)
    }
}

/// Witte sneeuwheuvels onderaan een achtergrond.
struct SnowyHillsDecorationView: View {
    var body: some View {
        Canvas { context, size in
            let hills: [(CGRect, Color)] = [
                (
                    CGRect(x: -size.width * 0.30, y: size.height * 0.82, width: size.width * 0.95, height: size.height * 0.40),
                    .white.opacity(0.28)
                ),
                (
                    CGRect(x: size.width * 0.42, y: size.height * 0.84, width: size.width * 0.90, height: size.height * 0.38),
                    .white.opacity(0.38)
                ),
                (
                    CGRect(x: size.width * 0.02, y: size.height * 0.92, width: size.width * 1.05, height: size.height * 0.30),
                    .white.opacity(0.55)
                )
            ]

            for (rect, color) in hills {
                context.fill(Ellipse().path(in: rect), with: .color(color))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Geanimeerde sneeuwval voor de preview in het resultaatscherm.
/// Wordt nooit in de export gerenderd — die gebruikt de statische UIImage.
struct AnimatedSnowfallOverlay: View {

    private struct Flake {
        let x: CGFloat
        let speed: Double
        let size: CGFloat
        let phase: Double
        let drift: CGFloat
        let opacity: Double
    }

    @State private var flakes: [Flake] = (0..<36).map { _ in
        Flake(
            x: .random(in: 0...1),
            speed: .random(in: 18...46),
            size: .random(in: 2...5),
            phase: .random(in: 0...1),
            drift: .random(in: 4...16),
            opacity: .random(in: 0.45...0.9)
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                let travel = Double(size.height + 30)

                for flake in flakes {
                    let y = (time * flake.speed + flake.phase * travel)
                        .truncatingRemainder(dividingBy: travel) - 15
                    let x = flake.x * size.width
                        + CGFloat(sin(time * 0.8 + flake.phase * 8)) * flake.drift
                    let rect = CGRect(x: x, y: CGFloat(y), width: flake.size, height: flake.size)

                    context.fill(
                        Ellipse().path(in: rect),
                        with: .color(.white.opacity(flake.opacity))
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
