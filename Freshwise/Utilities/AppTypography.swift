import SwiftUI

enum AppTypography {
    static let screenTitle = Font.system(.largeTitle, design: .default, weight: .bold)
    static let title2Emphasized = Font.system(.title2, design: .default, weight: .bold)
    static let sectionTitle = Font.system(.title3, design: .default, weight: .semibold)
    static let cardTitle = Font.system(.headline, design: .default, weight: .bold)
    static let body = Font.system(.body)
    static let bodyEmphasized = Font.system(.body, weight: .semibold)
    static let secondary = Font.system(.subheadline)
    static let secondaryEmphasized = Font.system(.subheadline, weight: .semibold)
    static let footnote = Font.system(.footnote)
    static let footnoteEmphasized = Font.system(.footnote, weight: .semibold)
    static let caption = Font.system(.caption)
    static let captionEmphasized = Font.system(.caption, weight: .semibold)
    static let button = Font.system(.body, weight: .bold)
}
