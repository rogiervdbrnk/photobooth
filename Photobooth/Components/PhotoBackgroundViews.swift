import SwiftUI

/// Schakelt tussen de verschillende feestelijke foto-achtergrondweergaven.
struct PhotoBackgroundView: View {
    let style: PhotoBackgroundStyle

    var body: some View {
        switch style {
        case .none:
            EmptyView()
        case .confetti:
            ConfettiBackground()
        case .gold:
            GoldBackground()
        case .hearts:
            HeartsBackground()
        case .stars:
            StarBackground()
        case .rainbow:
            RainbowBackground()
        case .winterWonderland:
            WinterWonderlandBackground()
        case .santaScene:
            SantaSceneBackground()
        case .christmasTree:
            ChristmasTreeBackground()
        }
    }
}

// MARK: - Individuele achtergrondweergaven

private struct ConfettiBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#FFD1E6"), Color(hex: "#FF8FB8")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            ConfettiPatternView().opacity(0.5)
        }
    }
}

private struct GoldBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#FFF7E0"), Color(hex: "#FFD166"), Color(hex: "#F5A623")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            // Subtiele glinstering via emoji-accenten
            Text("✨").font(.system(size: 32)).position(x: 50, y: 30).opacity(0.4)
            Text("🌟").font(.system(size: 24)).position(x: 310, y: 80).opacity(0.35)
            Text("✨").font(.system(size: 20)).position(x: 180, y: 320).opacity(0.3)
        }
        .allowsHitTesting(false)
    }
}

private struct HeartsBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#FFB3C1"), Color(hex: "#FF6B9D"), Color(hex: "#C94C7A")],
                startPoint: .top,
                endPoint: .bottom
            )
            Text("❤️").font(.system(size: 30)).position(x: 60, y: 50).opacity(0.4)
            Text("💕").font(.system(size: 24)).position(x: 320, y: 140).opacity(0.35)
            Text("💝").font(.system(size: 28)).position(x: 200, y: 300).opacity(0.3)
            Text("💖").font(.system(size: 22)).position(x: 100, y: 380).opacity(0.35)
        }
        .allowsHitTesting(false)
    }
}

private struct StarBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1A0533"), Color(hex: "#3B1B6E"), Color(hex: "#6C3FB5")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            StarDecorationView()
            ConfettiPatternView().opacity(0.15)
        }
    }
}

private struct RainbowBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(hex: "#FF8FB8"),
                Color(hex: "#FFD166"),
                Color(hex: "#A8E6CF"),
                Color(hex: "#8EC5FF"),
                Color(hex: "#C9A7FF")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
