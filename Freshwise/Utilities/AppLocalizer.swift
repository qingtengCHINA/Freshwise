import Foundation

enum AppLocalizer {
    static func string(_ key: String) -> String {
        let language = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.simplifiedChinese.rawValue
        guard
            let path = Bundle.main.path(forResource: language, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else {
            return key
        }

        let value = NSLocalizedString(key, bundle: bundle, comment: "")
        return value == key ? key : value
    }

    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        let language = UserDefaults.standard.string(forKey: "appLanguage") ?? AppLanguage.simplifiedChinese.rawValue
        return String(format: string(key), locale: Locale(identifier: language), arguments: arguments)
    }
}
