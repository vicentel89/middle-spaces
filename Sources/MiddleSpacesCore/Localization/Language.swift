import Foundation

/// The languages of the interface. The raw value is the ISO 639-1 code.
public enum Language: String, CaseIterable {
    case english = "en"
    case chinese = "zh"
    case hindi = "hi"
    case spanish = "es"
    case arabic = "ar"
    case french = "fr"
    case german = "de"
    case portuguese = "pt"
    case italian = "it"

    /// The first of the user's preferred languages that is supported, or English.
    public static func preferred(from identifiers: [String] = Locale.preferredLanguages) -> Language {
        identifiers.lazy
            .compactMap { $0.split(whereSeparator: { $0 == "-" || $0 == "_" }).first }
            .compactMap { Language(rawValue: $0.lowercased()) }
            .first ?? .english
    }

    /// The name of the language in the language itself.
    public var nativeName: String {
        switch self {
        case .english: return "English"
        case .chinese: return "简体中文"
        case .hindi: return "हिन्दी"
        case .spanish: return "Español"
        case .arabic: return "العربية"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .portuguese: return "Português"
        case .italian: return "Italiano"
        }
    }

    public var isRightToLeft: Bool { self == .arabic }
}
