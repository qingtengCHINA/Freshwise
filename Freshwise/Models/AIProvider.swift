import Foundation

enum AIProvider: String, CaseIterable, Codable, Identifiable {
    case mimo
    case kimi
    case gemini
    case other

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .mimo: "Mimo"
        case .kimi: "Kimi"
        case .gemini: "Gemini"
        case .other: "其他"
        }
    }

    var defaultBaseURL: String {
        switch self {
        case .mimo: "https://api.xiaomimimo.com/v1"
        case .kimi: "https://api.moonshot.cn/v1"
        case .gemini: "https://generativelanguage.googleapis.com/v1beta"
        case .other: ""
        }
    }

    var isGemini: Bool { self == .gemini }
}

enum AIModelVisionSupport: String, Codable, Hashable {
    case unknown
    case supported
    case unsupported
}

struct AIModelCandidate: Identifiable, Codable, Hashable {
    let id: String
    var displayName: String
    var visionSupport: AIModelVisionSupport = .unknown

    var isVisionSupported: Bool {
        visionSupport == .supported
    }
}

struct AIModelConfiguration: Codable, Hashable {
    let provider: AIProvider
    let baseURL: String
    let modelID: String
}
