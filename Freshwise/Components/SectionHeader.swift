import SwiftUI

struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(AppLocalizer.string(title))
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppTheme.text)

            Spacer()

            if let actionTitle, let action {
                Button(AppLocalizer.string(actionTitle), action: action)
                    .font(AppTypography.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(minHeight: 44)
            }
        }
    }
}
