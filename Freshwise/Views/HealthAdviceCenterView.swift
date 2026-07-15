import SwiftUI

struct HealthAdviceCenterView: View {
    private let viewModel = HealthAdviceViewModel()
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "健康建议")

            NavigationLink {
                HealthAdviceDetailView(advice: viewModel.featuredItem)
            } label: {
                featuredCard(viewModel.featuredItem)
            }
            .buttonStyle(InteractiveCardStyle())

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.items.dropFirst()) { advice in
                    NavigationLink {
                        HealthAdviceDetailView(advice: advice)
                    } label: {
                        HealthAdviceCompactCard(advice: advice)
                    }
                    .buttonStyle(InteractiveCardStyle())
                }
            }
        }
    }

    private func featuredCard(_ advice: HealthAdvice) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(AppLocalizer.string("今日建议"))
                        .font(AppTypography.captionEmphasized)
                        .foregroundStyle(advice.tone.foregroundColor)

                    Text(AppLocalizer.string(advice.title))
                        .font(AppTypography.title2Emphasized)
                        .foregroundStyle(AppTheme.text)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(AppLocalizer.string(advice.subtitle))
                        .font(AppTypography.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 12)

                Image(systemName: advice.iconName)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(advice.tone.foregroundColor)
                    .frame(width: 52, height: 52)
                    .background(advice.tone.backgroundColor, in: Circle())
            }

            HStack(spacing: 8) {
                Label(AppLocalizer.string(advice.category), systemImage: "heart.text.square.fill")
                    .font(AppTypography.captionEmphasized)
                    .foregroundStyle(advice.tone.foregroundColor)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(advice.tone.backgroundColor.opacity(0.9), lineWidth: 1)
        }
    }
}

private struct HealthAdviceCompactCard: View {
    let advice: HealthAdvice

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: advice.iconName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(advice.tone.foregroundColor)
                .frame(width: 42, height: 42)
                .background(advice.tone.backgroundColor, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Spacer(minLength: 2)

            Text(AppLocalizer.string(advice.title))
                .font(AppTypography.footnoteEmphasized)
                .foregroundStyle(AppTheme.text)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalizer.string(advice.category))
                .font(AppTypography.captionEmphasized)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 142, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.5), lineWidth: 1)
        }
    }
}

extension HealthAdviceTone {
    var foregroundColor: Color {
        switch self {
        case .green: AppTheme.primary
        case .blue: Color(light: 0x0A5C9A, dark: 0x8CCBFF)
        case .orange: AppTheme.orange
        case .red: AppTheme.red
        case .purple: Color(light: 0x6B4EA0, dark: 0xD6C2FF)
        }
    }

    var backgroundColor: Color {
        switch self {
        case .green: AppTheme.primarySoft.opacity(0.72)
        case .blue: Color(light: 0xD8ECFF, dark: 0x143B57)
        case .orange: AppTheme.orangeSoft.opacity(0.88)
        case .red: AppTheme.redSoft.opacity(0.9)
        case .purple: Color(light: 0xE9DDFF, dark: 0x3D2E5C)
        }
    }
}
