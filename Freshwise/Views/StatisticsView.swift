import SwiftData
import SwiftUI

struct StatisticsView: View {
    @Query(sort: \FoodItem.createdAt, order: .reverse) private var foods: [FoodItem]
    private let viewModel = StatisticsViewModel()

    var body: some View {
        let metrics = viewModel.monthlyMetrics(from: foods)
        let score = viewModel.kitchenHealthScore(from: foods)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppLocalizer.string("浪费报告"))
                            .font(AppTypography.screenTitle)
                            .foregroundStyle(AppTheme.text)
                        Text(AppLocalizer.string("本月库存健康度"))
                            .font(AppTypography.secondary)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer()
                    Text(Date().formatted(.dateTime.month().year()))
                        .font(AppTypography.captionEmphasized)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(AppTheme.card, in: Capsule())
                        .overlay(Capsule().stroke(AppTheme.outline.opacity(0.55), lineWidth: 1))
                }
                .padding(.top, 12)

                healthScore(score)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(metrics) { metric in
                        MetricCard(title: metric.title, value: metric.value, subtitle: metric.subtitle, status: metric.status)
                            .frame(minHeight: 130)
                    }
                }

                recommendation(score: score)

                HealthAdviceCenterView()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    private func healthScore(_ score: Int) -> some View {
        VStack(spacing: 16) {
            HealthScoreRing(score: score)

            Text(AppLocalizer.string("分数会根据已过期、今天到期和临期库存自动变化。"))
                .font(AppTypography.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private func recommendation(score: Int) -> some View {
        let text: String
        if score >= 85 {
            text = "库存管理状态很好。继续保持先吃临期食品、及时标记已食用的习惯。"
        } else if score >= 60 {
            text = "本月有一些临期压力。建议把快到期食品集中放在冷藏室显眼位置。"
        } else {
            text = "过期风险偏高。建议先清点已过期食品，再减少同类食品的重复采购。"
        }

        return AdviceCard(title: "本月建议", bodyText: text, systemImage: "chart.line.uptrend.xyaxis")
    }
}
