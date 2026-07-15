import Foundation

struct FoodStatusSnapshot: Equatable {
    let status: FoodStatus
    let daysRemaining: Int
    let totalShelfLifeDays: Int
    let remainingRatio: Double
    let progress: Double

    var remainingText: String {
        switch status {
        case .consumed: AppLocalizer.string("已食用")
        case .discarded: AppLocalizer.string("已丢弃")
        case .expired: AppLocalizer.format("已过期天数格式", abs(daysRemaining))
        case .today: AppLocalizer.string("今天到期")
        default: AppLocalizer.format("还剩天数格式", daysRemaining)
        }
    }
}

enum FoodStatusCalculator {
    static func snapshot(for food: FoodItem, referenceDate: Date = .now, calendar: Calendar = .current) -> FoodStatusSnapshot {
        if food.consumedDate != nil {
            return FoodStatusSnapshot(status: .consumed, daysRemaining: 0, totalShelfLifeDays: 0, remainingRatio: 0, progress: 1)
        }

        if food.discardedDate != nil {
            return FoodStatusSnapshot(status: .discarded, daysRemaining: 0, totalShelfLifeDays: 0, remainingRatio: 0, progress: 1)
        }

        let today = calendar.startOfDay(for: referenceDate)
        let expiryDay = calendar.startOfDay(for: food.expirationDate)
        let startDay = calendar.startOfDay(for: food.shelfLifeStartDate)
        let daysRemaining = calendar.dateComponents([.day], from: today, to: expiryDay).day ?? 0
        let totalDays = max(calendar.dateComponents([.day], from: startDay, to: expiryDay).day ?? 1, 1)
        let remainingRatio = max(0, min(1, Double(daysRemaining) / Double(totalDays)))

        let status: FoodStatus
        if expiryDay < today {
            status = .expired
        } else if calendar.isDate(expiryDay, inSameDayAs: today) {
            status = .today
        } else if remainingRatio >= 0.60 {
            status = .fresh
        } else if remainingRatio > 0.05 {
            status = .watch
        } else {
            status = .soon
        }

        return FoodStatusSnapshot(
            status: status,
            daysRemaining: daysRemaining,
            totalShelfLifeDays: totalDays,
            remainingRatio: remainingRatio,
            progress: 1 - remainingRatio
        )
    }

    static func status(for food: FoodItem, referenceDate: Date = .now, calendar: Calendar = .current) -> FoodStatus {
        snapshot(for: food, referenceDate: referenceDate, calendar: calendar).status
    }
}
