import SwiftUI

extension View {
    /// Liquid glass on iOS 26 and later; a frosted look with a thin bright edge before that.
    @ViewBuilder
    func islandGlass(cornerRadius: CGFloat, clear: Bool = true, dim: Double = 0.14) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(iOS 26.0, *) {
            self
                .background(Color.black.opacity(dim), in: shape)
                .glassEffect(clear ? Glass.clear : Glass.regular, in: shape)
        } else {
            self
                .background(Color.black.opacity(dim), in: shape)
                .background(.ultraThinMaterial, in: shape)
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.08), .white.opacity(0.35)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.8)
                )
                .shadow(color: .black.opacity(0.3), radius: 18, y: 8)
        }
    }
}

/// A capsule glass button, like the Reply / Mark read / Mute buttons in the samples.
struct GlassCapsuleButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .islandGlass(cornerRadius: 22, clear: true, dim: 0.05)
    }
}

/// A glass card used on the app's home screen.
struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .islandGlass(cornerRadius: 26, clear: false, dim: 0.10)
    }
}
