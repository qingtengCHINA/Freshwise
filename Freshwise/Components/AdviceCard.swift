import SwiftUI

struct AdviceCard: View {
    let title: String
    let bodyText: String
    var systemImage = "sparkles"

    var body: some View {
        AppCard(surface: AppTheme.surface, border: AppTheme.outline.opacity(0.45)) {
            content
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(AppLocalizer.string(title), systemImage: systemImage)
                .font(AppTypography.captionEmphasized)
                .foregroundStyle(AppTheme.primary)

            Text(AppLocalizer.string(bodyText))
                .font(AppTypography.footnote)
                .foregroundStyle(AppTheme.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalizer.string(ShelfLifeAdvisor.safetyDisclaimer))
                .font(AppTypography.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
    }
}
