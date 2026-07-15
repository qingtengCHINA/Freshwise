import SwiftUI
import UIKit

enum AppTheme {
    static let background = Color(light: 0xF8F9FA, dark: 0x101412)
    static let card = Color(light: 0xFFFFFF, dark: 0x1A201D)
    static let surface = Color(light: 0xF3F4F5, dark: 0x242B27)
    static let surfaceHigh = Color(light: 0xE7E8E9, dark: 0x303832)
    static let primary = Color(light: 0x0F5238, dark: 0x7BDDAA)
    static let primaryContainer = Color(light: 0x2D6A4F, dark: 0x1F6A49)
    static let primarySoft = Color(light: 0xB1F0CE, dark: 0x214934)
    static let orange = Color(light: 0x895100, dark: 0xFFC47B)
    static let orangeSoft = Color(light: 0xFFDDBC, dark: 0x5A3A18)
    static let red = Color(light: 0xBA1A1A, dark: 0xFFB4AB)
    static let redSoft = Color(light: 0xFFDAD6, dark: 0x5C1F1B)
    static let text = Color(light: 0x191C1D, dark: 0xEDF3EF)
    static let secondaryText = Color(light: 0x404943, dark: 0xB9C7BE)
    static let outline = Color(light: 0xBFC9C1, dark: 0x46534B)
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    init(light: UInt, dark: UInt, alpha: Double = 1) {
        self.init(
            UIColor { traits in
                UIColor(
                    hex: traits.userInterfaceStyle == .dark ? dark : light,
                    alpha: alpha
                )
            }
        )
    }
}

private extension UIColor {
    convenience init(hex: UInt, alpha: Double = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension FoodStatus {
    var foregroundColor: Color {
        switch self {
        case .fresh, .consumed: AppTheme.primary
        case .watch, .soon, .today: AppTheme.orange
        case .expired, .discarded: AppTheme.red
        }
    }

    var backgroundColor: Color {
        switch self {
        case .fresh, .consumed: AppTheme.primarySoft.opacity(0.65)
        case .watch, .soon, .today: AppTheme.orangeSoft.opacity(0.85)
        case .expired, .discarded: AppTheme.redSoft.opacity(0.9)
        }
    }
}
