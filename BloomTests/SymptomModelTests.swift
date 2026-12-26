import XCTest
import UIKit
@testable import Bloom

final class SymptomModelTests: XCTestCase {
    func testEveryCategoryHasAUniqueIllustrationName() {
        let names = Set(SymptomCategory.allCases.map(\.illustrationName))

        XCTAssertEqual(names.count, SymptomCategory.allCases.count)
    }

    func testEveryCategoryIllustrationLoadsFromAssetCatalog() {
        for category in SymptomCategory.allCases {
            let image = UIImage(named: category.illustrationName)
            XCTAssertNotNil(image, "Missing illustration for \(category.rawValue)")
            XCTAssertGreaterThan(image?.size.width ?? 0, 0)
            XCTAssertGreaterThan(image?.size.height ?? 0, 0)
        }
    }

    func testEverySymptomUsesItsCategoryIllustration() {
        for symptom in SymptomType.allCases {
            XCTAssertNotNil(UIImage(named: symptom.category.illustrationName), "Missing illustration for \(symptom.rawValue)")
        }
    }
}
