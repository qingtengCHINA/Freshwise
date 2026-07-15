import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: AppLocalizer.string("系统（默认）")
        case .light: AppLocalizer.string("浅色")
        case .dark: AppLocalizer.string("深色")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"
    case korean = "ko"
    case japanese = "ja"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .english: AppLocalizer.string("English")
        case .simplifiedChinese: AppLocalizer.string("简体中文")
        case .korean: AppLocalizer.string("한국어")
        case .japanese: AppLocalizer.string("日本語")
        }
    }

    var locale: Locale {
        Locale(identifier: rawValue)
    }
}
