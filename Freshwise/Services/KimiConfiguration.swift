import Foundation

struct KimiConfiguration {
    let apiKey: String
    let endpoint: URL
    let model: String

    static var current: KimiConfiguration {
        let bundleValues = Bundle.main.generatedSecrets
        let apiKey = bundleValues["MOONSHOT_API_KEY"] ?? ""
        let endpointString = bundleValues["KIMI_API_BASE_URL"] ?? "https://api.kimi.com/coding/v1/chat/completions"
        let endpoint = normalizedEndpoint(from: endpointString)
        let model = bundleValues["KIMI_VISION_MODEL"]?.isEmpty == false ? bundleValues["KIMI_VISION_MODEL"]! : "kimi-2.5"

        return KimiConfiguration(
            apiKey: apiKey.trimmingCharacters(in: .whitespacesAndNewlines),
            endpoint: endpoint,
            model: model
        )
    }

    private static func normalizedEndpoint(from rawValue: String) -> URL {
        guard var components = URLComponents(string: rawValue) else {
            return URL(string: "https://api.kimi.com/coding/v1/chat/completions")!
        }

        if components.path.hasSuffix("/chat/completions") == false {
            let trimmedPath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if trimmedPath == "coding/v1" {
                components.path = "/coding/v1/chat/completions"
            }
        }

        return components.url ?? URL(string: "https://api.kimi.com/coding/v1/chat/completions")!
    }
}

private extension Bundle {
    var generatedSecrets: [String: String] {
        guard
            let url = url(forResource: "GeneratedSecrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
            let dictionary = object as? [String: String]
        else {
            return [:]
        }
        return dictionary
    }
}
