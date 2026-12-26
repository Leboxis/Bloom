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
          "records": {
            "2026-12-01": {
              "id": "2026-12-01",
              "period": {
                "flow": "medium",
                "notes": "",
                "loggedAt": "2026-12-01T00:00:00Z"
              },
              "notes": []
            }
          },
          "trackingStartDate": "2026-12-01T00:00:00Z"
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let payload = try decoder.decode(BloomPersistencePayload.self, from: data)

        XCTAssertTrue(payload.settings.calendarStyle == .bloomNative)
        XCTAssertEqual(payload.records.count, 1)
        XCTAssertNil(payload.records["2026-12-01"]?.ovulation)
        XCTAssertEqual(payload.preferences ?? .default, .default)
    }

    func testPreferencesAndOvulationRoundTrip() throws {
        let date = try XCTUnwrap(Calendar(identifier: .gregorian).date(
            from: DateComponents(year: 2026, month: 12, day: 15)
        ))
        let preferences = UserPreferences(
            hormoneContext: .perimenopause,
            trackingGoal: .conception,
            neutralLanguageEnabled: true,
            wellnessSuggestionsEnabled: false,
            prospectiveSymptomTrackingEnabled: true,
            prospectiveSymptomTrackingStartDate: date,
            healthKitImportEnabled: true
        )
        let ovulation = OvulationEntry(method: .cervicalMucus, loggedAt: date, notes: "Test")
        let payload = BloomPersistencePayload(
            settings: .defaultSettings(),
            records: ["2026-12-15": DayRecord(id: "2026-12-15", ovulation: ovulation)],
            trackingStartDate: date,
            preferences: preferences
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(payload)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let decoded = try decoder.decode(BloomPersistencePayload.self, from: data)

        XCTAssertEqual(decoded.preferences, preferences)
        XCTAssertEqual(decoded.records["2026-12-15"]?.ovulation, ovulation)
    }

    func testLegacyPreferencesDecodeWithoutProspectiveStartDate() throws {
        let json = """
        {
          "hormoneContext": "naturalCycle",
          "trackingGoal": "general",
          "neutralLanguageEnabled": false,
          "wellnessSuggestionsEnabled": true,
          "prospectiveSymptomTrackingEnabled": false,
          "healthKitImportEnabled": false
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))

        let preferences = try JSONDecoder().decode(UserPreferences.self, from: data)

        XCTAssertEqual(preferences, .default)
        XCTAssertNil(preferences.prospectiveSymptomTrackingStartDate)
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
