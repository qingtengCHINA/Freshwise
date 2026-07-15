import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class FoodDetailViewModel {
    var isEditing = false
    var errorMessage: String?

    func markConsumed(_ food: FoodItem, modelContext: ModelContext) {
        food.consumedDate = .now
        food.discardedDate = nil
        food.updatedAt = .now
        let foodID = food.id
        Task { await NotificationScheduler.shared.cancelNotifications(foodID: foodID) }
        save(modelContext)
    }

    func markDiscarded(_ food: FoodItem, modelContext: ModelContext) {
        food.discardedDate = .now
        food.consumedDate = nil
        food.updatedAt = .now
        let foodID = food.id
        Task { await NotificationScheduler.shared.cancelNotifications(foodID: foodID) }
        save(modelContext)
    }

    func delete(_ food: FoodItem, modelContext: ModelContext) {
        let foodID = food.id
        Task { await NotificationScheduler.shared.cancelNotifications(foodID: foodID) }
        modelContext.delete(food)
        save(modelContext)
    }

    func updateDates(_ food: FoodItem, modelContext: ModelContext) async {
        food.updatedAt = .now
        save(modelContext)
        await NotificationScheduler.shared.rescheduleNotifications(for: food)
    }

    private func save(_ modelContext: ModelContext) {
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
