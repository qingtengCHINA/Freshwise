import SwiftUI

struct HealthAdviceDetailView: View {
    let advice: HealthAdvice
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                    .opacity(hasAppeared ? 1 : 0)
                    .offset(y: reduceMotion || hasAppeared ? 0 : 8)
                textSection(title: "重点", iconName: "heart.text.square.fill", items: advice.highlights)
                textSection(title: "建议行动", iconName: "checklist.checked", items: advice.actions)
                safetySection
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(AppLocalizer.string(advice.title))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !hasAppeared else { return }
            withAnimation(reduceMotion ? FreshwiseMotion.reducedStateChange : FreshwiseMotion.layout) {
                hasAppeared = true
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                Label(AppLocalizer.string(advice.category), systemImage: "sparkles")
                    .font(AppTypography.captionEmphasized)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .foregroundStyle(advice.tone.foregroundColor)
                    .background(advice.tone.backgroundColor, in: Capsule())

                Spacer()

                Image(systemName: advice.iconName)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(advice.tone.foregroundColor)
                    .frame(width: 56, height: 56)
                    .background(advice.tone.backgroundColor, in: Circle())
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalizer.string(advice.title))
                    .font(AppTypography.title2Emphasized)
                    .foregroundStyle(AppTheme.text)
                    .fixedSize(horizontal: false, vertical: true)

                Text(AppLocalizer.string(advice.subtitle))
                    .font(AppTypography.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(advice.tone.backgroundColor.opacity(0.95), lineWidth: 1.2)
        }
    }

    private func textSection(title: String, iconName: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(AppLocalizer.string(title), systemImage: iconName)
                .font(AppTypography.bodyEmphasized)
                .foregroundStyle(AppTheme.text)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(advice.tone.foregroundColor)
                            .frame(width: 7, height: 7)
                            .padding(.top, 7)

                        Text(AppLocalizer.string(item))
                            .font(AppTypography.body)
                            .foregroundStyle(AppTheme.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(14)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
            }
        }
    }

    private var safetySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(AppLocalizer.string("安全提醒"), systemImage: "exclamationmark.shield.fill")
                .font(AppTypography.footnoteEmphasized)
                .foregroundStyle(AppTheme.red)

            Text(AppLocalizer.string(advice.safetyNote))
                .font(AppTypography.footnote)
                .foregroundStyle(AppTheme.text)
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalizer.string("食品健康建议仅供日常管理参考，不能替代医生、营养师或食品安全监管建议。"))
                .font(AppTypography.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppTheme.redSoft.opacity(0.42), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.red.opacity(0.25), lineWidth: 1)
        }
    }
}
