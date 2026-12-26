import XCTest
@testable import Bloom

final class LocalizationTests: XCTestCase {
    func testInclusiveFrenchLanguageRoundTrip() {
        let language = AppLanguage.from(name: AppLanguage.frInclusive.rawValue)

        XCTAssertEqual(language, .frInclusive)
        XCTAssertTrue(language.isFrench)
        XCTAssertEqual(L10n.weekdaySymbols(lang: language), ["L", "M", "M", "J", "V", "S", "D"])
    }

    func testInclusiveFrenchUsesNeutralSymptomTitles() {
        XCTAssertEqual(SymptomType.happy.localizedTitle(lang: .fr), "Heureuse")
        XCTAssertEqual(SymptomType.happy.localizedTitle(lang: .frInclusive), "Bonne humeur")
        XCTAssertEqual(SymptomType.happy.localizedTitle(lang: .en), "Happy")
    }

    func testFrenchAndEnglishSwitching() {
        XCTAssertEqual(L10n.t("Today", fr: "Aujourd’hui", lang: .fr), "Aujourd’hui")
        XCTAssertEqual(L10n.t("Today", fr: "Aujourd’hui", lang: .frInclusive), "Aujourd’hui")
        XCTAssertEqual(L10n.t("Today", fr: "Aujourd’hui", lang: .en), "Today")
    }
}
