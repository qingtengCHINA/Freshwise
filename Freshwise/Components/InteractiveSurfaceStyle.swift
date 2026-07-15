import SwiftUI

struct InteractiveCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.94 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}

struct FreshwisePrimaryButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.button)
            .padding(.vertical, 14)
            .foregroundStyle(Color.white)
            .background(AppTheme.primary.opacity(configuration.isPressed ? 0.82 : 1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}

struct FreshwiseSecondaryButtonStyle: ButtonStyle {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.button)
            .padding(.vertical, 14)
            .foregroundStyle(color)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(color.opacity(configuration.isPressed ? 0.5 : 1), lineWidth: 1.5)
            }
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(FreshwiseMotion.press, value: configuration.isPressed)
    }
}

struct AppCard<Content: View>: View {
    let cornerRadius: CGFloat
    let surface: Color
    let border: Color
    @ViewBuilder let content: Content

    init(
        cornerRadius: CGFloat = 16,
        surface: Color = AppTheme.card,
        border: Color = AppTheme.outline.opacity(0.55),
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.surface = surface
        self.border = border
        self.content = content()
    }

    var body: some View {
        content
            .background(surface, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(border, lineWidth: 1)
            }
    }
}
