import Foundation

enum FoodStatus: String, Codable, CaseIterable, Identifiable {
    case fresh
    case watch
    case soon
    case today
    case expired
    case consumed
    case discarded

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fresh: "新鲜"
        case .watch: "关注"
        case .soon: "尽快"
        case .today: "今天到期"
        case .expired: "已过期"
        case .consumed: "已食用"
        case .discarded: "已丢弃"
        }
    }

    var iconName: String {
        switch self {
        case .fresh: "leaf.fill"
        case .watch: "eye.fill"
        case .soon: "exclamationmark.triangle.fill"
        case .today: "calendar.badge.clock"
        case .expired: "xmark.octagon.fill"
        case .consumed: "checkmark.circle.fill"
        case .discarded: "trash.fill"
        }
    }
}

enum FoodCategory: String, Codable, CaseIterable, Identifiable {
    case fruit = "水果"
    case vegetable = "蔬菜"
    case meat = "肉蛋"
    case drink = "饮品"
    case leftovers = "剩菜"
    case packaged = "包装食品"
    case frozen = "冷冻食品"
    case snack = "零食"
    case other = "其他"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .fruit: "apple.logo"
        case .vegetable: "carrot.fill"
        case .meat: "fish.fill"
        case .drink: "waterbottle.fill"
        case .leftovers: "takeoutbag.and.cup.and.straw.fill"
        case .packaged: "shippingbox.fill"
        case .frozen: "snowflake"
        case .snack: "birthday.cake.fill"
        case .other: "fork.knife"
        }
    }
}

enum StorageLocation: String, Codable, CaseIterable, Identifiable {
    case fridge = "冷藏室"
    case freezer = "冷冻室"
    case pantry = "常温区"
    case countertop = "台面"
    case other = "其他"

    var id: String { rawValue }
}

enum FoodUnit: String, Codable, CaseIterable, Identifiable {
    case piece = "个"
    case bag = "袋"
    case can = "罐"
    case bottle = "瓶"
    case box = "盒"
    case gram = "克"
    case kilogram = "千克"
    case serving = "份"

    var id: String { rawValue }
}
