import Foundation

enum KimiVisionError: LocalizedError {
    case unavailable
    case httpFailure(Int, String)
    case invalidResponse
    case emptyContent

    var errorDescription: String? {
        switch self {
        case .unavailable: AppLocalizer.string("AI 视觉识别暂不可用，请稍后再试或手动录入。")
        case .httpFailure(let statusCode, let message): "\(AppLocalizer.format("AI视觉识别请求失败格式", statusCode))：\(message)"
        case .invalidResponse: AppLocalizer.string("AI 视觉识别结果无法解析。")
        case .emptyContent: AppLocalizer.string("AI 视觉识别结果为空。")
        }
    }
}

struct KimiVisionService {
    private let apiKey: String
    private let endpoint: URL
    private let session: URLSession

    init(configuration: KimiConfiguration = .current, session: URLSession = .shared) {
        self.apiKey = configuration.apiKey
        self.endpoint = configuration.endpoint
        self.model = configuration.model
        self.session = session
    }

    private let model: String

    func analyzeFoodImage(data: Data) async throws -> KimiFoodRecognitionResult {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw KimiVisionError.unavailable
        }

        let dataURL = "data:image/jpeg;base64,\(data.base64EncodedString())"
        let prompt = FoodRecognitionPrompt.make()

        let requestBody = KimiChatRequest(
            model: model,
            messages: [
                KimiMessage(role: "system", content: .text("你是家庭食品保鲜管理助手，输出结构化 JSON。")),
                KimiMessage(
                    role: "user",
                    content: .parts([
                        .text(prompt),
                        .imageURL(dataURL)
                    ])
                )
            ],
            responseFormat: KimiResponseFormat(type: "json_object"),
            temperature: 1,
            maxTokens: 4096
        )

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            let message = String(data: data, encoding: .utf8)?.prefix(240) ?? ""
            throw KimiVisionError.httpFailure(statusCode, String(message))
        }

        let chatResponse = try JSONDecoder().decode(KimiChatResponse.self, from: data)
        guard let content = chatResponse.choices.first?.message.bestContent, !content.isEmpty else {
            throw KimiVisionError.emptyContent
        }

        return try decodeRecognition(from: content)
    }

    func decodeRecognition(from text: String) throws -> KimiFoodRecognitionResult {
        guard
            let start = text.firstIndex(of: "{"),
            let end = text.lastIndex(of: "}")
        else {
            throw KimiVisionError.invalidResponse
        }

        let jsonText = String(text[start...end])
        guard let data = jsonText.data(using: .utf8) else {
            throw KimiVisionError.invalidResponse
        }

        let payload = try JSONDecoder().decode(KimiPayload.self, from: data)
        let recognizedName = payload.name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeName = recognizedName?.isEmpty == false ? (recognizedName ?? "未命名食品") : "未命名食品"
        let inferredMeasurement = measurement(from: payload.quantityText)
        let normalizedQuantity = inferredMeasurement?.quantity ?? payload.quantity.flatMap { $0 > 0 ? $0 : nil }
        let normalizedShelfLifeDays = payload.shelfLifeDays
            ?? payload.shelfLifeMaxDays
            ?? payload.shelfLifeMinDays
        let normalizedShelfLifeMinDays = (payload.shelfLifeMinDays ?? normalizedShelfLifeDays).flatMap { $0 > 0 ? $0 : nil }
        let normalizedShelfLifeMaxDays = (payload.shelfLifeMaxDays ?? normalizedShelfLifeDays).flatMap { $0 > 0 ? $0 : nil }
        let inferredUnit = payload.unit ?? inferredMeasurement?.unitRawValue ?? unitFromQuantityText(payload.quantityText)
        return KimiFoodRecognitionResult(
            name: safeName,
            category: category(from: payload.category),
            quantity: normalizedQuantity,
            unit: inferredUnit.flatMap(FoodUnit.init(rawValue:)),
            storageLocation: payload.storageLocation.map { storageLocation(from: $0) },
            isOpened: payload.isOpened,
            shelfLifeMinDays: normalizedShelfLifeMinDays,
            shelfLifeMaxDays: normalizedShelfLifeMaxDays,
            nutritionText: payload.nutritionText ?? "",
            extractedText: payload.extractedText ?? "",
            notes: payload.notes ?? "",
            aiSummary: payload.aiSummary ?? ""
        )
    }

    private func category(from rawValue: String?) -> FoodCategory {
        guard let rawValue else { return .other }
        let normalized = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if let category = FoodCategory(rawValue: normalized) {
            return category
        }

        if normalized.contains("肉") || normalized.contains("蛋") {
            return .meat
        }
        if normalized.contains("饮") || normalized.contains("奶") || normalized.contains("水") {
            return .drink
        }
        if normalized.contains("冷冻") || normalized.contains("速冻") {
            return .frozen
        }
        if normalized.contains("剩") || normalized.contains("熟食") {
            return .leftovers
        }
        if normalized.contains("零食")
            || normalized.contains("坚果")
            || normalized.contains("炒货")
            || normalized.contains("饼干")
            || normalized.contains("糖果")
            || normalized.contains("膨化") {
            return .snack
        }
        if normalized.contains("包装") || normalized.contains("罐装") || normalized.contains("预包装") {
            return .packaged
        }
        if normalized.contains("果") || normalized.contains("梨") || normalized.contains("苹果") {
            return .fruit
        }
        if normalized.contains("菜") || normalized.contains("蔬") {
            return .vegetable
        }
        return .other
    }

    private func storageLocation(from rawValue: String) -> StorageLocation {
        let normalized = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if let location = StorageLocation(rawValue: normalized) {
            return location
        }

        if normalized.contains("冷藏") || normalized.contains("冰箱") {
            return .fridge
        }
        if normalized.contains("冷冻") || normalized.contains("冻") {
            return .freezer
        }
        if normalized.contains("常温")
            || normalized.contains("室温")
            || normalized.contains("阴凉")
            || normalized.contains("干燥")
            || normalized.contains("避光") {
            return .pantry
        }
        if normalized.contains("台面") {
            return .countertop
        }
        return .other
    }

    private func unitFromQuantityText(_ text: String?) -> String? {
        guard let text else { return nil }
        let normalized = text.lowercased()
        if normalized.contains("kg") || normalized.contains("千克") || normalized.contains("公斤") {
            return FoodUnit.kilogram.rawValue
        }
        if normalized.contains("g") || normalized.contains("克") {
            return FoodUnit.gram.rawValue
        }
        if normalized.contains("罐") || normalized.contains("听") {
            return FoodUnit.can.rawValue
        }
        return FoodUnit.allCases.first { text.contains($0.rawValue) }?.rawValue
    }

    private func measurement(from text: String?) -> (quantity: Double, unitRawValue: String)? {
        guard let text else { return nil }
        let normalized = text.lowercased()
        let patterns: [(String, FoodUnit)] = [
            (#"(?:净含量|重量|规格)[^\d]*(\d+(?:\.\d+)?)\s*(kg|千克|公斤)"#, .kilogram),
            (#"(?:净含量|重量|规格)[^\d]*(\d+(?:\.\d+)?)\s*(g|克)"#, .gram),
            (#"(\d+(?:\.\d+)?)\s*(kg|千克|公斤)"#, .kilogram),
            (#"(\d+(?:\.\d+)?)\s*(g|克)"#, .gram),
            (#"(\d+(?:\.\d+)?)\s*(罐|听)"#, .can),
            (#"(\d+(?:\.\d+)?)\s*(瓶)"#, .bottle),
            (#"(\d+(?:\.\d+)?)\s*(袋)"#, .bag),
            (#"(\d+(?:\.\d+)?)\s*(盒)"#, .box),
            (#"(\d+(?:\.\d+)?)\s*(份)"#, .serving),
            (#"(\d+(?:\.\d+)?)\s*(个)"#, .piece)
        ]

        for (pattern, unit) in patterns {
            guard let match = normalized.range(of: pattern, options: .regularExpression) else { continue }
            let matchedText = String(normalized[match])
            guard let numberRange = matchedText.range(of: #"\d+(\.\d+)?"#, options: .regularExpression),
                  let quantity = Double(String(matchedText[numberRange])),
                  quantity > 0 else {
                continue
            }
            return (quantity, unit.rawValue)
        }

        return nil
    }
}

private struct KimiChatRequest: Encodable {
    let model: String
    let messages: [KimiMessage]
    let responseFormat: KimiResponseFormat?
    let temperature: Double
    let maxTokens: Int

    private enum CodingKeys: String, CodingKey {
        case model
        case messages
        case responseFormat = "response_format"
        case temperature
        case maxTokens = "max_tokens"
    }
}

private struct KimiResponseFormat: Encodable {
    let type: String
}

private struct KimiMessage: Encodable {
    let role: String
    let content: KimiMessageContent
}

private enum KimiMessageContent: Encodable {
    case text(String)
    case parts([KimiContentPart])

    func encode(to encoder: Encoder) throws {
        switch self {
        case .text(let text):
            var container = encoder.singleValueContainer()
            try container.encode(text)
        case .parts(let parts):
            var container = encoder.singleValueContainer()
            try container.encode(parts)
        }
    }
}

private enum KimiContentPart: Encodable {
    case text(String)
    case imageURL(String)

    private enum CodingKeys: String, CodingKey {
        case type
        case text
        case imageURL = "image_url"
    }

    private enum ImageURLKeys: String, CodingKey {
        case url
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let text):
            try container.encode("text", forKey: .type)
            try container.encode(text, forKey: .text)
        case .imageURL(let url):
            try container.encode("image_url", forKey: .type)
            var imageContainer = container.nestedContainer(keyedBy: ImageURLKeys.self, forKey: .imageURL)
            try imageContainer.encode(url, forKey: .url)
        }
    }
}

private struct KimiChatResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable {
            let content: String?
            let reasoningContent: String?

            var bestContent: String? {
                if let content, content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                    return content
                }
                return reasoningContent
            }

            private enum CodingKeys: String, CodingKey {
                case content
                case reasoningContent = "reasoning_content"
            }
        }

        let message: Message
    }

    let choices: [Choice]
}

private struct KimiPayload: Decodable {
    let name: String?
    let category: String?
    let quantity: Double?
    let quantityText: String?
    let unit: String?
    let storageLocation: String?
    let isOpened: Bool?
    let shelfLifeDays: Int?
    let shelfLifeMinDays: Int?
    let shelfLifeMaxDays: Int?
    let nutritionText: String?
    let extractedText: String?
    let notes: String?
    let aiSummary: String?

    private enum CodingKeys: String, CodingKey {
        case name
        case chineseName = "名称"
        case category
        case chineseCategory = "分类"
        case quantity
        case chineseQuantity = "数量"
        case unit
        case chineseUnit = "单位"
        case storageLocation
        case chineseStorageLocation = "存放位置"
        case isOpened
        case shelfLifeDays
        case shelfLifeMinDays
        case shelfLifeMaxDays
        case expirationDays
        case chineseShelfLife = "保质期"
        case nutritionText
        case chineseNutritionText = "营养成分表"
        case extractedText
        case packageText = "包装文字"
        case notes
        case chineseNotes = "备注"
        case aiSummary
        case aiAdvice = "AI建议"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = container.decodeFlexibleString(for: .chineseName) ?? container.decodeFlexibleString(for: .name)
        category = container.decodeFlexibleString(for: .chineseCategory) ?? container.decodeFlexibleString(for: .category)
        quantity = container.decodeFlexibleDouble(for: .chineseQuantity) ?? container.decodeFlexibleDouble(for: .quantity)
        quantityText = container.decodeFlexibleString(for: .chineseQuantity) ?? container.decodeFlexibleString(for: .quantity)
        unit = container.decodeFlexibleString(for: .chineseUnit) ?? container.decodeFlexibleString(for: .unit)
        storageLocation = container.decodeFlexibleString(for: .chineseStorageLocation) ?? container.decodeFlexibleString(for: .storageLocation)
        isOpened = container.decodeFlexibleBool(for: .isOpened)
        shelfLifeDays = container.decodeFlexibleInt(for: .chineseShelfLife)
            ?? container.decodeFlexibleInt(for: .shelfLifeDays)
            ?? container.decodeFlexibleInt(for: .expirationDays)
        shelfLifeMinDays = container.decodeFlexibleInt(for: .shelfLifeMinDays)
        shelfLifeMaxDays = container.decodeFlexibleInt(for: .shelfLifeMaxDays)
        nutritionText = container.decodeFlexibleString(for: .chineseNutritionText) ?? container.decodeFlexibleString(for: .nutritionText)
        extractedText = container.decodeFlexibleString(for: .packageText) ?? container.decodeFlexibleString(for: .extractedText)
        notes = container.decodeFlexibleString(for: .chineseNotes) ?? container.decodeFlexibleString(for: .notes)
        aiSummary = container.decodeFlexibleString(for: .aiAdvice) ?? container.decodeFlexibleString(for: .aiSummary)
    }
}

private extension KeyedDecodingContainer {
    func decodeFlexibleString(for key: Key) -> String? {
        if let string = try? decode(String.self, forKey: key) {
            return string
        }
        if let int = try? decode(Int.self, forKey: key) {
            return String(int)
        }
        if let double = try? decode(Double.self, forKey: key) {
            return double.rounded() == double ? String(Int(double)) : String(double)
        }
        if let bool = try? decode(Bool.self, forKey: key) {
            return bool ? "true" : "false"
        }
        if let value = try? decode(FlexibleJSONValue.self, forKey: key) {
            return value.textValue
        }
        return nil
    }

    func decodeFlexibleDouble(for key: Key) -> Double? {
        if let double = try? decode(Double.self, forKey: key) {
            return double
        }
        if let int = try? decode(Int.self, forKey: key) {
            return Double(int)
        }
        guard let string = try? decode(String.self, forKey: key) else {
            return nil
        }
        return Self.firstNumber(in: string).map(Double.init)
    }

    func decodeFlexibleInt(for key: Key) -> Int? {
        if let int = try? decode(Int.self, forKey: key) {
            return int
        }
        if let double = try? decode(Double.self, forKey: key) {
            return Int(double.rounded())
        }
        guard let string = try? decode(String.self, forKey: key) else {
            return nil
        }
        return Self.firstNumber(in: string)
    }

    func decodeFlexibleBool(for key: Key) -> Bool? {
        if let bool = try? decode(Bool.self, forKey: key) {
            return bool
        }
        guard let string = try? decode(String.self, forKey: key).lowercased() else {
            return nil
        }
        if ["true", "yes", "1", "已开封", "开封"].contains(string) {
            return true
        }
        if ["false", "no", "0", "未开封", "未开启"].contains(string) {
            return false
        }
        return nil
    }

    private static func firstNumber(in string: String) -> Int? {
        let pattern = #"\d+(\.\d+)?"#
        guard let range = string.range(of: pattern, options: .regularExpression) else {
            return nil
        }
        return Double(String(string[range])).map { Int($0.rounded()) }
    }
}

private enum FlexibleJSONValue: Decodable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: FlexibleJSONValue])
    case array([FlexibleJSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode([String: FlexibleJSONValue].self) {
            self = .object(value)
        } else if let value = try? container.decode([FlexibleJSONValue].self) {
            self = .array(value)
        } else {
            self = .null
        }
    }

    var textValue: String {
        switch self {
        case .string(let value):
            value
        case .number(let value):
            value.rounded() == value ? String(Int(value)) : String(value)
        case .bool(let value):
            value ? "true" : "false"
        case .object(let dictionary):
            dictionary
                .sorted { $0.key < $1.key }
                .map { "\($0.key): \($0.value.textValue)" }
                .joined(separator: "\n")
        case .array(let values):
            values.map(\.textValue).joined(separator: "\n")
        case .null:
            ""
        }
    }
}
