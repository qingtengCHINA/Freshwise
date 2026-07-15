import Foundation
import SwiftData

enum LegacySampleDataCleaner {
    private static let legacyNames: Set<String> = [
        "有机鸡蛋",
        "杏仁奶",
        "切开西瓜",
        "青椒",
        "剩菜咖喱",
        "冷冻水饺"
    ]

    @MainActor
    static func removeSeededFoodsIfPresent(modelContext: ModelContext) {
        do {
            let descriptor = FetchDescriptor<FoodItem>()
            let foods = try modelContext.fetch(descriptor)
            let seededFoods = foods.filter { food in
                legacyNames.contains(food.name)
                    && food.imageData == nil
                    && food.extractedText.isEmpty
            }

            guard !seededFoods.isEmpty else { return }

            for food in seededFoods {
                modelContext.delete(food)
            }
            try modelContext.save()
        } catch {
            assertionFailure("Failed to remove legacy sample data: \(error.localizedDescription)")
        }
    }
}
