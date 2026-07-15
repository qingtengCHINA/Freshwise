import Foundation
import Security

enum CustomAIModelStore {
    private static let configurationKey = "customAIModelConfiguration"
    private static let keychainService = "com.qingteng.freshwise.custom-ai"
    private static let keychainAccount = "api-key"

    static func load() -> (configuration: AIModelConfiguration, apiKey: String)? {
        guard
            let data = UserDefaults.standard.data(forKey: configurationKey),
            let configuration = try? JSONDecoder().decode(AIModelConfiguration.self, from: data),
            let apiKey = readAPIKey(),
            apiKey.isEmpty == false
        else {
            return nil
        }
        return (configuration, apiKey)
    }

    static var summary: String {
        load()?.configuration.modelID ?? AppLocalizer.string("未配置")
    }

    static func save(configuration: AIModelConfiguration, apiKey: String) throws {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedKey.isEmpty == false else { throw CustomAIModelStoreError.emptyAPIKey }

        let data = try JSONEncoder().encode(configuration)
        try writeAPIKey(trimmedKey)
        UserDefaults.standard.set(data, forKey: configurationKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: configurationKey)
        deleteAPIKey()
    }

    private static func readAPIKey() -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private static func writeAPIKey(_ apiKey: String) throws {
        let data = Data(apiKey.utf8)
        let status = SecItemUpdate(baseQuery as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var query = baseQuery
            query[kSecValueData as String] = data
            query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            let addStatus = SecItemAdd(query as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw CustomAIModelStoreError.keychainFailure(addStatus) }
        } else if status != errSecSuccess {
            throw CustomAIModelStoreError.keychainFailure(status)
        }
    }

    private static func deleteAPIKey() {
        SecItemDelete(baseQuery as CFDictionary)
    }

    private static var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
    }
}

enum CustomAIModelStoreError: LocalizedError {
    case emptyAPIKey
    case keychainFailure(OSStatus)

    var errorDescription: String? {
        switch self {
        case .emptyAPIKey:
            AppLocalizer.string("请先填写 API Key")
        case .keychainFailure:
            AppLocalizer.string("自定义模型保存失败，请重试。")
        }
    }
}
