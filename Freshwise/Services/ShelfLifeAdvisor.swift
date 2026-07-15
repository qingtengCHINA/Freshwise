import Foundation

struct ShelfLifeAdvice: Equatable {
    let minDays: Int
    let maxDays: Int
    let reason: String

    var displayText: String {
        minDays == maxDays ? AppLocalizer.format("天数格式", minDays) : AppLocalizer.format("天数范围格式", minDays, maxDays)
    }
}

enum ShelfLifeAdvisor {
    static func localAdvice(name: String, category: FoodCategory, storage: StorageLocation, isOpened: Bool) -> ShelfLifeAdvice? {
        let normalizedName = name.lowercased()

        if normalizedName.contains("西瓜"), storage == .fridge {
            return ShelfLifeAdvice(minDays: 3, maxDays: 3, reason: AppLocalizer.string("切开的西瓜冷藏通常建议 3 天内食用。"))
        }

        if category == .leftovers, storage == .fridge {
            return ShelfLifeAdvice(minDays: 2, maxDays: 2, reason: AppLocalizer.string("剩菜冷藏通常建议 2 天内吃完。"))
        }

        if normalizedName.contains("牛奶"), isOpened, storage == .fridge {
            return ShelfLifeAdvice(minDays: 3, maxDays: 5, reason: AppLocalizer.string("已开封牛奶冷藏通常建议 3-5 天内饮用。"))
        }

        if category == .meat, storage == .fridge {
            return ShelfLifeAdvice(minDays: 1, maxDays: 2, reason: AppLocalizer.string("生肉冷藏通常建议 1-2 天内处理。"))
        }

        if storage == .freezer || category == .frozen {
            return ShelfLifeAdvice(minDays: 30, maxDays: 90, reason: AppLocalizer.string("冷冻食品保鲜时间更长，但仍需参考包装说明。"))
        }

        return nil
    }

    static let safetyDisclaimer = "AI 与建议保鲜期限仅作参考，请结合食品外观、气味、储存条件和包装说明判断。"
}
