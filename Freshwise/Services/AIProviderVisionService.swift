import Foundation

enum AIProviderError: LocalizedError {
    case invalidURL
    case missingConfiguration
    case httpFailure(Int, String)
    case invalidModelsResponse
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            AppLocalizer.string("Provider URL 无效")
        case .missingConfiguration:
            AppLocalizer.string("请先填写 Provider URL 和 API Key")
        case .httpFailure(let statusCode, let message):
            "HTTP \(statusCode)：\(message)"
        case .invalidModelsResponse:
            AppLocalizer.string("模型列表格式无法识别")
        case .emptyResponse:
            AppLocalizer.string("模型没有返回有效内容")
        }
    }
}

struct AIProviderVisionService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchModels(
        provider: AIProvider,
        baseURL: String,
        apiKey: String
    ) async throws -> [AIModelCandidate] {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIProviderError.missingConfiguration
        }

        let base = try normalizedBaseURL(from: baseURL)
        let endpoint = base.appendingPathComponent("models")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        addAuthentication(to: &request, provider: provider, apiKey: apiKey)

        let data = try await requestData(request)
        if provider.isGemini {
            let response = try JSONDecoder().decode(GeminiModelsResponse.self, from: data)
            return response.models
                .filter { $0.supportedGenerationMethods?.contains("generateContent") ?? true }
                .map {
                    AIModelCandidate(
                        id: normalizedModelID($0.name),
                        displayName: $0.displayName ?? normalizedModelID($0.name),
                        visionSupport: heuristicVisionSupport(provider: provider, modelID: $0.name)
                    )
                }
                .filter { $0.id.isEmpty == false }
        }

        let response = try JSONDecoder().decode(OpenAIModelsResponse.self, from: data)
        return response.data.map {
            AIModelCandidate(
                id: $0.id,
                displayName: $0.id,
                visionSupport: heuristicVisionSupport(provider: provider, modelID: $0.id)
            )
        }
    }

    func detectVisionModels(
        provider: AIProvider,
        baseURL: String,
        apiKey: String,
        models: [AIModelCandidate],
        imageData: Data? = nil
    ) async -> [AIModelCandidate] {
        let probeImage = imageData ?? Self.probeImageData
        var results: [AIModelCandidate] = []

        for model in models.prefix(24) {
            do {
                try await testVision(
                    provider: provider,
                    baseURL: baseURL,
                    apiKey: apiKey,
                    modelID: model.id,
                    imageData: probeImage
                )
                var supported = model
                supported.visionSupport = .supported
                results.append(supported)
            } catch {
                var unsupported = model
                unsupported.visionSupport = .unsupported
                results.append(unsupported)
            }
        }

        return results
    }

    func testVision(
        provider: AIProvider,
        baseURL: String,
        apiKey: String,
        modelID: String,
        imageData: Data? = nil
    ) async throws {
        guard !modelID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIProviderError.emptyResponse
        }

        let probeImage = imageData ?? Self.probeImageData
        let text = try await requestText(
            provider: provider,
            baseURL: baseURL,
            apiKey: apiKey,
            modelID: modelID,
            imageData: probeImage,
            prompt: "请只回复 OK，用于测试你是否支持图片理解。"
        )
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            throw AIProviderError.emptyResponse
        }
    }

    func analyzeFoodImage(
        provider: AIProvider,
        baseURL: String,
        apiKey: String,
        modelID: String,
        imageData: Data
    ) async throws -> KimiFoodRecognitionResult {
        let text = try await requestText(
            provider: provider,
            baseURL: baseURL,
            apiKey: apiKey,
            modelID: modelID,
            imageData: imageData,
            prompt: FoodRecognitionPrompt.make()
        )

        let decoderService = KimiVisionService(
            configuration: KimiConfiguration(
                apiKey: "",
                endpoint: URL(string: "https://localhost.invalid")!,
                model: modelID
            )
        )
        return try decoderService.decodeRecognition(from: text)
    }

    private func requestText(
        provider: AIProvider,
        baseURL: String,
        apiKey: String,
        modelID: String,
        imageData: Data,
        prompt: String
    ) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIProviderError.missingConfiguration
        }

        if provider.isGemini {
            return try await requestGeminiText(
                baseURL: baseURL,
                apiKey: apiKey,
                modelID: modelID,
                imageData: imageData,
                prompt: prompt
            )
        }

        return try await requestOpenAICompatibleText(
            provider: provider,
            baseURL: baseURL,
            apiKey: apiKey,
            modelID: modelID,
            imageData: imageData,
            prompt: prompt
        )
    }

    private func requestOpenAICompatibleText(
        provider: AIProvider,
        baseURL: String,
        apiKey: String,
        modelID: String,
        imageData: Data,
        prompt: String
    ) async throws -> String {
        let endpoint = try normalizedBaseURL(from: baseURL).appendingPathComponent("chat/completions")
        let dataURL = "data:\(imageMimeType(for: imageData));base64,\(imageData.base64EncodedString())"
        let body = AIChatRequest(
            model: modelID,
            messages: [
                AIChatMessage(role: "system", content: .text("你是家庭食品保鲜管理助手，输出结构化 JSON。")),
                AIChatMessage(
                    role: "user",
                    content: .parts([
                        AIContentPart(type: "text", text: prompt, imageURL: nil),
                        AIContentPart(type: "image_url", text: nil, imageURL: AIImageURL(url: dataURL))
                    ])
                )
            ],
            responseFormat: prompt == FoodRecognitionPrompt.make() ? AIResponseFormat(type: "json_object") : nil,
            maxTokens: provider == .mimo ? nil : 4096,
            maxCompletionTokens: provider == .mimo ? 4096 : nil
        )

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        addAuthentication(to: &request, provider: provider, apiKey: apiKey)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let data = try await requestData(request)
        let response = try JSONDecoder().decode(AIChatResponse.self, from: data)
        guard let message = response.choices.first?.message else {
            throw AIProviderError.emptyResponse
        }
        let content = message.content?.textValue ?? message.reasoningContent ?? ""
        guard content.isEmpty == false else { throw AIProviderError.emptyResponse }
        return content
    }

    private func requestGeminiText(
        baseURL: String,
        apiKey: String,
        modelID: String,
        imageData: Data,
        prompt: String
    ) async throws -> String {
        let base = try normalizedBaseURL(from: baseURL)
        let modelPath = normalizedModelID(modelID)
        let endpoint = base.appendingPathComponent("models/\(modelPath):generateContent")
        let body = GeminiGenerateRequest(
            contents: [
                GeminiContent(parts: [
                    GeminiPart(text: prompt, inlineData: nil),
                    GeminiPart(text: nil, inlineData: GeminiInlineData(mimeType: imageMimeType(for: imageData), data: imageData.base64EncodedString()))
                ])
            ],
            generationConfig: prompt == FoodRecognitionPrompt.make()
                ? GeminiGenerationConfig(responseMimeType: "application/json")
                : nil
        )

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        addAuthentication(to: &request, provider: .gemini, apiKey: apiKey)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let data = try await requestData(request)
        let response = try JSONDecoder().decode(GeminiGenerateResponse.self, from: data)
        let text = response.candidates
            .flatMap { $0.content?.parts ?? [] }
            .compactMap(\.text)
            .joined()
        guard text.isEmpty == false else { throw AIProviderError.emptyResponse }
        return text
    }

    private func requestData(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIProviderError.emptyResponse
        }
        guard 200..<300 ~= httpResponse.statusCode else {
            let message = String(data: data, encoding: .utf8)?.prefix(300) ?? ""
            throw AIProviderError.httpFailure(httpResponse.statusCode, String(message))
        }
        return data
    }

    private func addAuthentication(to request: inout URLRequest, provider: AIProvider, apiKey: String) {
        switch provider {
        case .mimo:
            request.addValue(apiKey, forHTTPHeaderField: "api-key")
        case .gemini:
            request.addValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        case .kimi, .other:
            request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
    }

    private func normalizedBaseURL(from rawValue: String) throws -> URL {
        var components = URLComponents(string: rawValue.trimmingCharacters(in: .whitespacesAndNewlines))
        guard let originalComponents = components, originalComponents.scheme != nil, originalComponents.host != nil else {
            throw AIProviderError.invalidURL
        }

        var path = originalComponents.path
        for suffix in ["/chat/completions", "/models"] where path.hasSuffix(suffix) {
            path.removeLast(suffix.count)
        }
        while path.hasSuffix("/") { path.removeLast() }
        components?.path = path
        guard let url = components?.url else { throw AIProviderError.invalidURL }
        return url
    }

    private func normalizedModelID(_ rawValue: String) -> String {
        rawValue.replacingOccurrences(of: "models/", with: "")
    }

    private func imageMimeType(for data: Data) -> String {
        if data.starts(with: [0x89, 0x50, 0x4E, 0x47]) {
            return "image/png"
        }
        return "image/jpeg"
    }

    private func heuristicVisionSupport(provider: AIProvider, modelID: String) -> AIModelVisionSupport {
        let normalized = modelID.lowercased()
        if provider == .mimo && normalized.contains("mimo-v2.5") { return .supported }
        if normalized.contains("vision")
            || normalized.contains("vl")
            || normalized.contains("gemini")
            || normalized.contains("kimi-k2.5")
            || normalized.contains("kimi-k2.6")
            || normalized.contains("kimi-k2.7") {
            return .supported
        }
        return .unknown
    }

    private static let probeImageData = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=")!
}

private struct OpenAIModelsResponse: Decodable {
    let data: [OpenAIModel]
}

private struct OpenAIModel: Decodable {
    let id: String
}

private struct GeminiModelsResponse: Decodable {
    let models: [GeminiModel]
}

private struct GeminiModel: Decodable {
    let name: String
    let displayName: String?
    let supportedGenerationMethods: [String]?
}

private struct AIChatRequest: Encodable {
    let model: String
    let messages: [AIChatMessage]
    let responseFormat: AIResponseFormat?
    let maxTokens: Int?
    let maxCompletionTokens: Int?

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case responseFormat = "response_format"
        case maxTokens = "max_tokens"
        case maxCompletionTokens = "max_completion_tokens"
    }
}

private struct AIChatMessage: Encodable {
    let role: String
    let content: AIChatContent
}

private enum AIChatContent: Encodable {
    case text(String)
    case parts([AIContentPart])

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .text(let value): try container.encode(value)
        case .parts(let value): try container.encode(value)
        }
    }
}

private struct AIContentPart: Encodable {
    let type: String
    let text: String?
    let imageURL: AIImageURL?

    enum CodingKeys: String, CodingKey {
        case type
        case text
        case imageURL = "image_url"
    }
}

private struct AIImageURL: Encodable {
    let url: String
}

private struct AIResponseFormat: Encodable {
    let type: String
}

private struct AIChatResponse: Decodable {
    let choices: [AIChoice]
}

private struct AIChoice: Decodable {
    let message: AIMessageResponse
}

private struct AIMessageResponse: Decodable {
    let content: AIResponseContent?
    let reasoningContent: String?

    enum CodingKeys: String, CodingKey {
        case content
        case reasoningContent = "reasoning_content"
    }
}

private enum AIResponseContent: Decodable {
    case text(String)
    case parts([AIResponsePart])

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(String.self) {
            self = .text(value)
        } else {
            self = .parts(try container.decode([AIResponsePart].self))
        }
    }

    var textValue: String? {
        switch self {
        case .text(let value): return value
        case .parts(let values): return values.compactMap(\.text).joined()
        }
    }
}

private struct AIResponsePart: Decodable {
    let text: String?
}

private struct GeminiGenerateRequest: Encodable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig?
}

private struct GeminiContent: Encodable {
    let role: String = "user"
    let parts: [GeminiPart]
}

private struct GeminiPart: Encodable {
    let text: String?
    let inlineData: GeminiInlineData?

    enum CodingKeys: String, CodingKey {
        case text
        case inlineData = "inline_data"
    }
}

private struct GeminiInlineData: Encodable {
    let mimeType: String
    let data: String

    enum CodingKeys: String, CodingKey {
        case mimeType = "mime_type"
        case data
    }
}

private struct GeminiGenerationConfig: Encodable {
    let responseMimeType: String

    enum CodingKeys: String, CodingKey {
        case responseMimeType = "response_mime_type"
    }
}

private struct GeminiGenerateResponse: Decodable {
    let candidates: [GeminiCandidate]
}

private struct GeminiCandidate: Decodable {
    let content: GeminiResponseContent?
}

private struct GeminiResponseContent: Decodable {
    let parts: [GeminiResponsePart]
}

private struct GeminiResponsePart: Decodable {
    let text: String?
}
