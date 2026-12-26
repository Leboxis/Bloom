import XCTest
@testable import Bloom

final class PersistenceCompatibilityTests: XCTestCase {
    func testLegacyCalendarStyleDecodesInPersistencePayload() throws {
        let json = """
        {
          "settings": {
            "lastPeriodStartDate": "2026-12-01T00:00:00Z",
            "periodDuration": 6,
            "cycleLength": 30,
            "isDarkMode": false,
            "hapticsEnabled": true,
            "faceIDEnabled": false,
            "calendarStyle": "BloomNative",
            "languageName": "English",
            "activeProfileName": "Personal"
          },
          "records": {},
          "trackingStartDate": "2026-12-01T00:00:00Z"
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let payload = try decoder.decode(BloomPersistencePayload.self, from: data)

        XCTAssertTrue(payload.settings.calendarStyle == .bloomNative)
        XCTAssertEqual(payload.records.count, 0)
    }

    func testCurrentCalendarStyleRoundTrip() throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(CalendarVisualStyle.bloomNative)
        let json = try XCTUnwrap(String(data: data, encoding: .utf8))

        let decoded = try JSONDecoder().decode(CalendarVisualStyle.self, from: data)

        XCTAssertEqual(json, "\"bloomNative\"")
        XCTAssertTrue(decoded == .bloomNative)
    }
}
