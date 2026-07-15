import SwiftData
import SwiftUI

struct HomeView: View {
    @Query(sort: \FoodItem.expirationDate) private var foods: [FoodItem]
    private let viewModel = HomeViewModel()
    let onAddFood: () -> Void

    init(onAddFood: @escaping () -> Void = {}) {
        self.onAddFood = onAddFood
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                metricGrid

                prioritySection

                recentSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, AppLayout.tabBarContentPadding)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(AppLocalizer.string("鲜知"))
                    .font(AppTypography.screenTitle)
                    .foregroundStyle(AppTheme.primary)

                Text(AppLocalizer.string("今天优先处理，减少浪费"))
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer()

        }
    }

    private var metricGrid: some View {
        let metrics = viewModel.metrics(from: foods)

        return HStack(spacing: 12) {
            if let first = metrics.first {
                MetricCard(title: first.title, value: first.value, subtitle: "库存总数", status: first.status, isPrimary: true)
            }

            VStack(spacing: 12) {
                ForEach(metrics.dropFirst()) { metric in
                    MetricCard(title: metric.title, value: metric.value, subtitle: nil, status: metric.status)
                }
            }
        }
    }

    private var prioritySection: some View {
        let priorityFoods = viewModel.priorityFoods(from: foods)

        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "今天优先处理", actionTitle: nil, action: nil)

            if priorityFoods.isEmpty {
                    EmptyStateCard(title: "今天没有紧急食品", subtitle: "库存状态不错，继续保持。", icon: "checkmark.seal.fill")
            } else {
                ForEach(priorityFoods.prefix(5)) { food in
                    NavigationLink {
                        FoodDetailView(food: food)
                    } label: {
                        FoodCard(food: food)
                    }
                    .buttonStyle(InteractiveCardStyle())
                }
            }
        }
    }

    private var recentSection: some View {
        let recentFoods = viewModel.recentFoods(from: foods)

        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "最近添加")

            if recentFoods.isEmpty {
                    EmptyStateCard(
                        title: "还没有库存",
                        subtitle: "去添加页拍照或手动录入第一件食品。",
                        icon: "tray",
                        actionTitle: "添加食品",
                        action: onAddFood
                    )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(recentFoods) { food in
                            NavigationLink {
                                FoodDetailView(food: food)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    FoodImageView(food: food, size: 128)
                                    Text(food.name)
                                        .font(AppTypography.cardTitle)
                                        .foregroundStyle(AppTheme.text)
                                        .lineLimit(1)
                                    Text(AppLocalizer.string(food.category.rawValue))
                                        .font(AppTypography.footnote)
                                        .foregroundStyle(AppTheme.secondaryText)
                                        .lineLimit(1)
                                }
                                .frame(width: 128, alignment: .leading)
                            }
                            .buttonStyle(InteractiveCardStyle())
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

}
