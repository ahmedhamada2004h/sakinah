import SwiftUI

/// Liquid Glass on iOS 26+, with a material + specular-edge fallback that keeps the
/// same silhouette and depth on earlier systems.
struct GlassSurface: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            content
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(colors: [Color.white.opacity(0.40),
                                                    Color.white.opacity(0.05),
                                                    Theme.gold.opacity(0.18)],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.black.opacity(0.22), radius: 20, x: 0, y: 12)
        }
    }
}

extension View {
    func glassSurface(cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassSurface(cornerRadius: cornerRadius))
    }

    /// Small glass control used in headers and toolbars.
    func glassControl(cornerRadius: CGFloat = 14) -> some View {
        self
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .glassSurface(cornerRadius: cornerRadius)
    }
}
