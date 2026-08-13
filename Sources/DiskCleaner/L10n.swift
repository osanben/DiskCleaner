import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system = "system"
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .system: return "language.system"
        case .simplifiedChinese: return "language.chinese"
        case .english: return "language.english"
        }
    }

    var resolvedIdentifier: String {
        switch self {
        case .system:
            return Locale.current.language.languageCode == "zh" ? "zh-Hans" : "en"
        case .simplifiedChinese, .english:
            return rawValue
        }
    }
}

enum L10n {
    static func text(_ key: String, language: AppLanguage = .system) -> String {
        let bundle = bundle(for: language)
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    static func format(_ key: String, language: AppLanguage, _ arguments: CVarArg...) -> String {
        format(key, language: language, arguments: arguments)
    }

    static func format(_ key: String, language: AppLanguage, arguments: [CVarArg]) -> String {
        String(format: text(key, language: language), locale: Locale(identifier: language.resolvedIdentifier), arguments: arguments)
    }

    static func catalog(_ source: String, language: AppLanguage) -> String {
        text(source, language: language)
    }

    private static func bundle(for language: AppLanguage) -> Bundle {
        let resourceBundle = Bundle.module
        let localization = language.resolvedIdentifier
        let path = resourceBundle.path(forResource: localization, ofType: "lproj")
            ?? resourceBundle.path(forResource: localization.lowercased(), ofType: "lproj")
        guard let path,
              let localizedBundle = Bundle(path: path) else {
            return resourceBundle
        }
        return localizedBundle
    }
}
