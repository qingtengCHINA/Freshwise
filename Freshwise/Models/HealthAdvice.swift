import Foundation

struct HealthAdvice: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    let iconName: String
    let tone: HealthAdviceTone
    let highlights: [String]
    let actions: [String]
    let safetyNote: String
}

enum HealthAdviceTone: String, Hashable {
    case green
    case blue
    case orange
    case red
    case purple
}
