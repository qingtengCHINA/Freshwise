import SwiftUI

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let status: FoodStatus
    var isPrimary = false

    var body: some View {
        AppCard(
            surface: isPrimary ? AppTheme.primary : status.backgroundColor,
            border: .clear
        ) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: status.iconName)
                        .font(.system(size: 22, weight: .semibold))
                    Spacer()
                    Text(AppLocalizer.string(title).uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Text(value)
                    .font(.system(size: isPrimary ? 36 : 26, weight: .bold, design: .rounded))
                    .monospacedDigit()

                if let subtitle {
                    Text(AppLocalizer.string(subtitle))
                        .font(.system(size: 14))
                        .lineLimit(1)
                        .opacity(0.9)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: isPrimary ? 148 : 68, alignment: .leading)
            .foregroundStyle(isPrimary ? Color.white : status.foregroundColor)
        }
    }
}
