import Foundation

struct StatisticMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let subtitle: String
    let status: FoodStatus
}

struct StatisticsViewModel {
    func monthlyMetrics(from foods: [FoodItem], referenceDate: Date = .now, calendar: Calendar = .current) -> [StatisticMetric] {
        let monthInterval = calendar.dateInterval(of: .month, for: referenceDate)

        func isThisMonth(_ date: Date?) -> Bool {
            guard let date, let monthInterval else { return false }
            return monthInterval.contains(date)
        }

        let added = foods.filter { isThisMonth($0.createdAt) }.count
        let consumed = foods.filter { isThisMonth($0.consumedDate) }.count
        let discarded = foods.filter { isThisMonth($0.discardedDate) }.count
        let expiring = foods.filter { [.watch, .soon, .today].contains(FoodStatusCalculator.status(for: $0)) }.count

        return [
            StatisticMetric(title: "本月添加", value: "\(added)", subtitle: "新入库食品", status: .fresh),
            StatisticMetric(title: "已食用", value: "\(consumed)", subtitle: "避免浪费", status: .consumed),
            StatisticMetric(title: "已丢弃", value: "\(discarded)", subtitle: "本月损耗", status: .discarded),
            StatisticMetric(title: "即将过期", value: "\(expiring)", subtitle: "需要优先处理", status: .soon)
        ]
    }

    func kitchenHealthScore(from foods: [FoodItem]) -> Int {
        let active = foods.filter { $0.consumedDate == nil && $0.discardedDate == nil }
        guard !active.isEmpty else { return 100 }

        let expired = active.filter { FoodStatusCalculator.status(for: $0) == .expired }.count
        let soon = active.filter { [.soon, .today].contains(FoodStatusCalculator.status(for: $0)) }.count
        let penalty = expired * 18 + soon * 8
        return max(0, min(100, 100 - penalty))
    }
}
