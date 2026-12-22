import XCTest
@testable import MiddleSpacesCore

final class LanguageTests: XCTestCase {
    func testEveryTextIsTranslatedInEveryLanguage() {
        for language in Language.allCases {
            for (label, value) in Mirror(reflecting: language.strings).children {
                XCTAssertFalse((value as? String ?? "").isEmpty, "\(language) \(label ?? "")")
            }
        }
    }

    func testPicksTheFirstSupportedLanguage() {
        XCTAssertEqual(Language.preferred(from: ["ja-JP", "pt-BR", "en-US"]), .portuguese)
        XCTAssertEqual(Language.preferred(from: ["zh-Hans-CN"]), .chinese)
    }

    func testFallsBackToEnglish() {
        XCTAssertEqual(Language.preferred(from: ["ja-JP"]), .english)
        XCTAssertEqual(Language.preferred(from: []), .english)
    }
}
