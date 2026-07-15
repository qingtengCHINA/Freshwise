import Foundation
import Observation

@Observable
@MainActor
final class CustomModelViewModel {
    var provider: AIProvider
    var baseURL: String
    var apiKey: String
    var models: [AIModelCandidate] = []
    var selectedModelID = ""
    var isWorking = false
    var statusMessage: String?
    var errorMessage: String?
    var isSaved = false

    private let service: AIProviderVisionService

    init(service: AIProviderVisionService = AIProviderVisionService()) {
        self.service = service
        if let saved = CustomAIModelStore.load() {
            provider = saved.configuration.provider
            baseURL = saved.configuration.baseURL
            apiKey = saved.apiKey
            selectedModelID = saved.configuration.modelID
            isSaved = true
        } else {
            provider = .mimo
            baseURL = AIProvider.mimo.defaultBaseURL
            apiKey = ""
            isSaved = false
        }
    }

    var canFetch: Bool {
        !baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isWorking
    }

    var visionModels: [AIModelCandidate] {
        models.filter(\.isVisionSupported)
    }

    var canSave: Bool {
        visionModels.contains { $0.id == selectedModelID } && !isWorking
    }

    func selectProvider(_ newProvider: AIProvider) {
        let previousDefault = provider.defaultBaseURL
        provider = newProvider
        if baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || baseURL == previousDefault {
            baseURL = newProvider.defaultBaseURL
        }
        models = []
        selectedModelID = ""
        statusMessage = nil
        errorMessage = nil
    }

    func fetchAndDetectModels() async {
        guard canFetch else {
            errorMessage = AppLocalizer.string("请先填写 Provider URL 和 API Key")
            return
        }

        isWorking = true
        statusMessage = AppLocalizer.string("正在获取模型")
        errorMessage = nil
        isSaved = false

        do {
            let fetchedModels = try await service.fetchModels(provider: provider, baseURL: baseURL, apiKey: apiKey)
            guard fetchedModels.isEmpty == false else {
                throw AIProviderError.invalidModelsResponse
            }
            statusMessage = AppLocalizer.string("正在检测视觉能力")
            let detectedModels = await service.detectVisionModels(
                provider: provider,
                baseURL: baseURL,
                apiKey: apiKey,
                models: fetchedModels
            )
            models = detectedModels
            if let firstVisionModel = detectedModels.first(where: { $0.isVisionSupported }) {
                selectedModelID = firstVisionModel.id
                statusMessage = AppLocalizer.format("检测到视觉模型格式", visionModels.count)
            } else {
                selectedModelID = ""
                statusMessage = nil
                errorMessage = AppLocalizer.string("没有检测到支持视觉的模型")
            }
        } catch {
            models = []
            selectedModelID = ""
            statusMessage = nil
            errorMessage = error.localizedDescription
        }

        isWorking = false
    }

    func testAndSave() async {
        guard canSave else {
            errorMessage = AppLocalizer.string("请先检测并选择支持视觉的模型")
            return
        }

        isWorking = true
        statusMessage = AppLocalizer.string("正在测试模型")
        errorMessage = nil

        do {
            try await service.testVision(
                provider: provider,
                baseURL: baseURL,
                apiKey: apiKey,
                modelID: selectedModelID
            )
            let configuration = AIModelConfiguration(provider: provider, baseURL: baseURL, modelID: selectedModelID)
            try CustomAIModelStore.save(configuration: configuration, apiKey: apiKey)
            isSaved = true
            statusMessage = AppLocalizer.string("测试成功，配置已保存")
        } catch {
            statusMessage = nil
            errorMessage = error.localizedDescription
        }

        isWorking = false
    }

    func clearSavedConfiguration() {
        CustomAIModelStore.clear()
        provider = .mimo
        baseURL = AIProvider.mimo.defaultBaseURL
        apiKey = ""
        models = []
        selectedModelID = ""
        isSaved = false
        statusMessage = AppLocalizer.string("自定义模型已清除")
        errorMessage = nil
    }
}
