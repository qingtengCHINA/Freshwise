import Foundation

struct KimiFoodRecognitionResult: Codable, Equatable {
    var name: String
    var category: FoodCategory
    var quantity: Double?
    var unit: FoodUnit?
    var storageLocation: StorageLocation?
    var isOpened: Bool?
    var shelfLifeMinDays: Int?
    var shelfLifeMaxDays: Int?
    var nutritionText: String
    var extractedText: String
    var notes: String
    var aiSummary: String

    static let localFallback = KimiFoodRecognitionResult(
        name: "识别中的食品",
        category: .other,
        quantity: nil,
        unit: nil,
        storageLocation: nil,
        isOpened: nil,
        shelfLifeMinDays: nil,
        shelfLifeMaxDays: nil,
        nutritionText: "",
        extractedText: "",
        notes: "AI 视觉识别暂不可用，已保留图片，可手动补全。",
        aiSummary: "请在项目根目录 `.env` 中配置 `MOONSHOT_API_KEY` 或 `KIMI_API_KEY`，默认将通过 Kimi Code API 发起视觉识别。"
    )
}
