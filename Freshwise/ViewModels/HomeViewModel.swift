import Foundation

struct HomeMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let status: FoodStatus
}

struct HomeViewModel {
    func priorityFoods(from foods: [FoodItem]) -> [FoodItem] {
        foods
            .filter { food in
                [.soon, .today, .expired, .watch].contains(FoodStatusCalculator.status(for: food))
            }
            .sorted { lhs, rhs in
                lhs.expirationDate < rhs.expirationDate
            }
    }

    func recentFoods(from foods: [FoodItem]) -> [FoodItem] {
        foods
            .filter { $0.consumedDate == nil && $0.discardedDate == nil }
            .sorted { $0.createdAt > $1.createdAt }
            .prefix(8)
            .map { $0 }
    }

    func metrics(from foods: [FoodItem]) -> [HomeMetric] {
        let active = foods.filter { $0.consumedDate == nil && $0.discardedDate == nil }
        let soon = active.filter { [.watch, .soon, .today].contains(FoodStatusCalculator.status(for: $0)) }
        let expired = active.filter { FoodStatusCalculator.status(for: $0) == .expired }

        return [
            HomeMetric(title: "总库存", value: "\(active.count)", status: .fresh),
            HomeMetric(title: "快到期", value: "\(soon.count)", status: .soon),
            HomeMetric(title: "已过期", value: "\(expired.count)", status: .expired)
        ]
    }
}
