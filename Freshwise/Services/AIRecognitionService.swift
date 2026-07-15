import Foundation

struct AIRecognitionService {
    private let providerService: AIProviderVisionService

    init(providerService: AIProviderVisionService = AIProviderVisionService()) {
        self.providerService = providerService
    }

    func analyzeFoodImage(data: Data) async throws -> KimiFoodRecognitionResult {
        if let saved = CustomAIModelStore.load() {
            do {
                return try await providerService.analyzeFoodImage(
                    provider: saved.configuration.provider,
                    baseURL: saved.configuration.baseURL,
                    apiKey: saved.apiKey,
                    modelID: saved.configuration.modelID,
                    imageData: data
                )
            } catch {
                // A broken custom provider must never make the built-in Kimi path unavailable.
            }
        }

        return try await KimiVisionService().analyzeFoodImage(data: data)
    }
}
