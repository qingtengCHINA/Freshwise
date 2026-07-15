import Foundation
import SwiftData

@Model
final class FoodItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var categoryRawValue: String
    var quantity: Double
    var unitRawValue: String
    var purchaseDate: Date
    var openedDate: Date?
    var expirationDate: Date
    var storageLocationRawValue: String
    var isOpened: Bool
    var nutritionText: String
    @Attribute(.externalStorage) var imageData: Data?
    var notes: String
    var reminderEnabled: Bool
    var consumedDate: Date?
    var discardedDate: Date?
    var createdAt: Date
    var updatedAt: Date
    var aiSummary: String
    var extractedText: String
    var suggestedShelfLifeMinDays: Int?
    var suggestedShelfLifeMaxDays: Int?

    init(
        id: UUID = UUID(),
        name: String,
        category: FoodCategory,
        quantity: Double,
        unit: FoodUnit,
        purchaseDate: Date,
        openedDate: Date? = nil,
        expirationDate: Date,
        storageLocation: StorageLocation,
        isOpened: Bool = false,
        nutritionText: String = "",
        imageData: Data? = nil,
        notes: String = "",
        reminderEnabled: Bool = true,
        consumedDate: Date? = nil,
        discardedDate: Date? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        aiSummary: String = "",
        extractedText: String = "",
        suggestedShelfLifeMinDays: Int? = nil,
        suggestedShelfLifeMaxDays: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryRawValue = category.rawValue
        self.quantity = quantity
        self.unitRawValue = unit.rawValue
        self.purchaseDate = purchaseDate
        self.openedDate = openedDate
        self.expirationDate = expirationDate
        self.storageLocationRawValue = storageLocation.rawValue
        self.isOpened = isOpened
        self.nutritionText = nutritionText
        self.imageData = imageData
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.consumedDate = consumedDate
        self.discardedDate = discardedDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.aiSummary = aiSummary
        self.extractedText = extractedText
        self.suggestedShelfLifeMinDays = suggestedShelfLifeMinDays
        self.suggestedShelfLifeMaxDays = suggestedShelfLifeMaxDays
    }

    var category: FoodCategory {
        get { FoodCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    var unit: FoodUnit {
        get { FoodUnit(rawValue: unitRawValue) ?? .piece }
        set { unitRawValue = newValue.rawValue }
    }

    var storageLocation: StorageLocation {
        get { StorageLocation(rawValue: storageLocationRawValue) ?? .other }
        set { storageLocationRawValue = newValue.rawValue }
    }

    var shelfLifeStartDate: Date {
        if isOpened, let openedDate {
            openedDate
        } else {
            purchaseDate
        }
    }

    var quantityDescription: String {
        let value = quantity.rounded() == quantity ? String(Int(quantity)) : String(format: "%.1f", quantity)
        return "\(value)\(AppLocalizer.string(unit.rawValue))"
    }
}
