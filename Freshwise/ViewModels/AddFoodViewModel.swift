import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class AddFoodViewModel {
    var name = ""
    var category: FoodCategory = .fruit
    var quantityText = "1"
    var unit: FoodUnit = .piece
    var purchaseDate = Date()
    var openedDate = Date()
    var hasOpenedDate = false
    var expirationDate = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
    var storageLocation: StorageLocation = .fridge
    var isOpened = false
    var nutritionText = ""
    var imageData: Data?
    var notes = ""
    var reminderEnabled = true
    var aiSummary = ""
    var extractedText = ""
    var suggestedShelfLifeMinDays: Int?
    var suggestedShelfLifeMaxDays: Int?
    var isPreparingImage = false
    var isAnalyzing = false
    var didCompleteRecognition = false
    var errorMessage: String?
    private var preservePrimaryFields = false
    private var lastRecognitionResult: KimiFoodRecognitionResult?

    var processingMessage: String? {
        if isPreparingImage {
            AppLocalizer.string("正在读取图片")
        } else if isAnalyzing {
            AppLocalizer.string("正在上传识别")
        } else {
            nil
        }
    }

    var isProcessingImage: Bool {
        processingMessage != nil
    }

    var recognizedFieldCount: Int {
        guard let result = lastRecognitionResult else { return 0 }
        return [
            !result.name.isEmpty,
            result.category != .other,
            result.quantity != nil,
            result.unit != nil,
            result.storageLocation != nil,
            !result.nutritionText.isEmpty,
            result.shelfLifeMaxDays != nil
        ].filter { $0 }.count
    }

    var needsManualReview: Bool {
        guard let result = lastRecognitionResult else { return true }
        return result.nutritionText.isEmpty || result.shelfLifeMaxDays == nil || result.category == .other || result.storageLocation == nil
    }

    var quantity: Double {
        Double(quantityText.replacingOccurrences(of: ",", with: ".")) ?? 1
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && expirationDate >= purchaseDate
    }

    var localShelfLifeAdvice: ShelfLifeAdvice? {
        ShelfLifeAdvisor.localAdvice(name: name, category: category, storage: storageLocation, isOpened: isOpened)
    }

    func applyTemplate(_ template: QuickFoodTemplate) {
        preservePrimaryFields = true
        name = template.defaultName
        category = template.category
        quantityText = template.quantityText
        unit = template.unit
        storageLocation = template.storageLocation
        isOpened = template.isOpened
        hasOpenedDate = template.isOpened
        openedDate = .now
        purchaseDate = .now
        suggestedShelfLifeMinDays = template.shelfLifeMinDays
        suggestedShelfLifeMaxDays = template.shelfLifeMaxDays
        expirationDate = Calendar.current.date(byAdding: .day, value: template.shelfLifeMaxDays, to: .now) ?? expirationDate
        notes = template.notes
    }

    func setImageData(_ data: Data?) {
        imageData = data
        didCompleteRecognition = false
        lastRecognitionResult = nil
    }

    func beginImageImport() {
        isPreparingImage = true
        didCompleteRecognition = false
        errorMessage = nil
    }

    func finishImageImport() {
        isPreparingImage = false
    }

    func analyzeImage() async {
        guard let imageData else { return }
        isAnalyzing = true
        errorMessage = nil

        do {
            let result = try await AIRecognitionService().analyzeFoodImage(data: imageData)
            applyRecognition(result)
        } catch KimiVisionError.unavailable {
            applyRecognition(.localFallback)
            errorMessage = KimiVisionError.unavailable.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }

        isAnalyzing = false
    }

    func applyRecognition(_ result: KimiFoodRecognitionResult) {
        if !result.name.isEmpty, name.isEmpty || name == KimiFoodRecognitionResult.localFallback.name {
            name = result.name
        }

        if preservePrimaryFields == false, result.category != .other {
            category = result.category
        }
        if preservePrimaryFields == false, let quantity = result.quantity, quantity > 0 {
            quantityText = quantity.rounded() == quantity ? String(Int(quantity)) : String(quantity)
        }
        if preservePrimaryFields == false, let unit = result.unit {
            self.unit = unit
        }
        if preservePrimaryFields == false, let storageLocation = result.storageLocation, storageLocation != .other {
            self.storageLocation = storageLocation
        }
        if preservePrimaryFields == false, let isOpened = result.isOpened {
            self.isOpened = isOpened
            hasOpenedDate = isOpened
        }

        nutritionText = result.nutritionText
        extractedText = result.extractedText
        notes = [notes, result.notes].filter { !$0.isEmpty }.joined(separator: "\n")
        aiSummary = result.aiSummary
        suggestedShelfLifeMinDays = result.shelfLifeMinDays
        suggestedShelfLifeMaxDays = result.shelfLifeMaxDays
        lastRecognitionResult = result

        if let maxDays = result.shelfLifeMaxDays, maxDays > 0 {
            expirationDate = Calendar.current.date(byAdding: .day, value: maxDays, to: purchaseDate) ?? expirationDate
        }

        didCompleteRecognition = true
    }

    func applyLocalAdvice() {
        guard let advice = localShelfLifeAdvice else { return }
        suggestedShelfLifeMinDays = advice.minDays
        suggestedShelfLifeMaxDays = advice.maxDays
        expirationDate = Calendar.current.date(byAdding: .day, value: advice.maxDays, to: isOpened ? openedDate : purchaseDate) ?? expirationDate
        if notes.isEmpty {
            notes = advice.reason
        }
    }

    func save(modelContext: ModelContext, notificationScheduler: NotificationScheduler = .shared) async {
        guard canSave else {
            errorMessage = "请填写名称，并确认保质期晚于购买日期。"
            return
        }

        let food = FoodItem(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            quantity: quantity,
            unit: unit,
            purchaseDate: purchaseDate,
            openedDate: hasOpenedDate ? openedDate : nil,
            expirationDate: expirationDate,
            storageLocation: storageLocation,
            isOpened: isOpened,
            nutritionText: nutritionText,
            imageData: imageData,
            notes: notes,
            reminderEnabled: reminderEnabled,
            aiSummary: aiSummary,
            extractedText: extractedText,
            suggestedShelfLifeMinDays: suggestedShelfLifeMinDays,
            suggestedShelfLifeMaxDays: suggestedShelfLifeMaxDays
        )

        modelContext.insert(food)
        do {
            try modelContext.save()
            await notificationScheduler.rescheduleNotifications(for: food)
            reset()
        } catch {
            errorMessage = "保存失败：\(error.localizedDescription)"
        }
    }

    func reset() {
        name = ""
        category = .fruit
        quantityText = "1"
        unit = .piece
        purchaseDate = .now
        openedDate = .now
        hasOpenedDate = false
        expirationDate = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
        storageLocation = .fridge
        isOpened = false
        nutritionText = ""
        imageData = nil
        notes = ""
        reminderEnabled = true
        aiSummary = ""
        extractedText = ""
        suggestedShelfLifeMinDays = nil
        suggestedShelfLifeMaxDays = nil
        isPreparingImage = false
        isAnalyzing = false
        didCompleteRecognition = false
        lastRecognitionResult = nil
        errorMessage = nil
        preservePrimaryFields = false
    }
}

struct QuickFoodTemplate: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let defaultName: String
    let category: FoodCategory
    let quantityText: String
    let unit: FoodUnit
    let storageLocation: StorageLocation
    let isOpened: Bool
    let shelfLifeMinDays: Int
    let shelfLifeMaxDays: Int
    let notes: String

    static let defaults: [QuickFoodTemplate] = [
        QuickFoodTemplate(
            title: "切开西瓜",
            defaultName: "切开西瓜",
            category: .fruit,
            quantityText: "1",
            unit: .box,
            storageLocation: .fridge,
            isOpened: true,
            shelfLifeMinDays: 3,
            shelfLifeMaxDays: 3,
            notes: "冷藏密封保存，建议 3 天内食用。"
        ),
        QuickFoodTemplate(
            title: "剩菜",
            defaultName: "剩菜",
            category: .leftovers,
            quantityText: "1",
            unit: .serving,
            storageLocation: .fridge,
            isOpened: true,
            shelfLifeMinDays: 2,
            shelfLifeMaxDays: 2,
            notes: "再次食用前请充分加热，并检查气味。"
        ),
        QuickFoodTemplate(
            title: "开封牛奶",
            defaultName: "已开封牛奶",
            category: .drink,
            quantityText: "1",
            unit: .bottle,
            storageLocation: .fridge,
            isOpened: true,
            shelfLifeMinDays: 3,
            shelfLifeMaxDays: 5,
            notes: "冷藏保存，饮用前确认气味和结块情况。"
        ),
        QuickFoodTemplate(
            title: "生肉",
            defaultName: "生肉",
            category: .meat,
            quantityText: "500",
            unit: .gram,
            storageLocation: .fridge,
            isOpened: false,
            shelfLifeMinDays: 1,
            shelfLifeMaxDays: 2,
            notes: "冷藏仅适合短期存放，不能及时烹饪建议冷冻。"
        ),
        QuickFoodTemplate(
            title: "冷冻食品",
            defaultName: "冷冻食品",
            category: .frozen,
            quantityText: "1",
            unit: .bag,
            storageLocation: .freezer,
            isOpened: false,
            shelfLifeMinDays: 30,
            shelfLifeMaxDays: 90,
            notes: "冷冻保存时间较长，但仍需参考包装日期和冷链状态。"
        )
    ]
}
