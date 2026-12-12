import SwiftUI

/// IJzige sneeuwvlokken in de hoeken van het fotoframe.
struct SnowflakeCornerOverlay: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(Color.white.opacity(0.7), lineWidth: 2)
            .overlay(
                ZStack {
                    cornerFlake(size: 22, alignment: .topLeading)
                    cornerFlake(size: 18, alignment: .topTrailing)
                    cornerFlake(size: 18, alignment: .bottomLeading)
                    cornerFlake(size: 22, alignment: .bottomTrailing)
                }
            )
    }

    private func cornerFlake(size: CGFloat, alignment: Alignment) -> some View {
        Text("❄️")
            .font(.system(size: size))
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
    }
}

/// Rode kerstman-rand met een witte bontstrook bovenaan.
struct SantaCornerOverlay: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.9), lineWidth: 3)

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.white.opacity(0.85))
                    .frame(height: 6)
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                Spacer(minLength: 0)
            }

            Text("🎅")
                .font(.system(size: 26))
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Text("🎁")
                .font(.system(size: 22))
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .allowsHitTesting(false)
    }
}

/// Dennengroene rand met kerstboom en gouden ster.
struct ChristmasTreeCornerOverlay: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color(hex: "#D4AF37").opacity(0.8), lineWidth: 2)

            Text("🎄")
                .font(.system(size: 24))
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

            Text("⭐️")
                .font(.system(size: 18))
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

            Text("✨")
                .font(.system(size: 16))
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .allowsHitTesting(false)
    }
}
