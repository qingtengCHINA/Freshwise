import SwiftUI

struct StatusBadge: View {
    let status: FoodStatus
    var text: String?

    var body: some View {
        Label(AppLocalizer.string(text ?? status.title), systemImage: status.iconName)
            .font(AppTypography.captionEmphasized)
            .labelStyle(.titleAndIcon)
            .lineLimit(1)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .foregroundStyle(status.foregroundColor)
            .background(status.backgroundColor, in: Capsule())
    }
}
