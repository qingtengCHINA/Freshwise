import SwiftUI

struct EmptyStateCard: View {
    let title: String
    let subtitle: String
    let icon: String
    var actionTitle: String?
    var action: (() -> Void)?

    init(
        title: String,
        subtitle: String,
        icon: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 46, height: 46)
                        .background(AppTheme.primarySoft.opacity(0.65), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppLocalizer.string(title))
                            .font(AppTypography.bodyEmphasized)
                            .foregroundStyle(AppTheme.text)
                        Text(AppLocalizer.string(subtitle))
                            .font(AppTypography.footnote)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }

                if let actionTitle, let action {
                    Button(AppLocalizer.string(actionTitle), action: action)
                        .buttonStyle(InteractiveCardStyle())
                        .font(AppTypography.footnoteEmphasized)
                        .foregroundStyle(AppTheme.primary)
                        .frame(minHeight: 44, alignment: .leading)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
