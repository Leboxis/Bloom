import XCTest
@testable import Bloom

final class CycleEngineTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    private var engine: CycleEngine {
        CycleEngine(calendar: calendar)
    }

    func testPredictionUsesNewerSettingsDateThanLoggedHistory() throws {
        let referenceDate = try date(26)
        let settings = settings(lastPeriodStart: try date(20))
        let records = periodRecords([try date(1)])

        let model = engine.predictionModel(
            referenceDate: referenceDate,
            settings: settings,
            records: records
        )

        XCTAssertEqual(model.anchorStartDate, try date(20))
    }

    func testPredictionUsesNewerLoggedDateThanSettings() throws {
        let referenceDate = try date(26)
        let settings = settings(lastPeriodStart: try date(1))
        let records = periodRecords([try date(20)])

        let model = engine.predictionModel(
            referenceDate: referenceDate,
            settings: settings,
            records: records
        )

        XCTAssertEqual(model.anchorStartDate, try date(20))
    }

    func testFuturePeriodsAreExcludedFromPredictionHistory() throws {
        let referenceDate = try date(10)
        let settings = settings(lastPeriodStart: try date(1))
        let records = periodRecords([try date(1), try date(20)])

        let model = engine.predictionModel(
            referenceDate: referenceDate,
            settings: settings,
            records: records
        )

        XCTAssertEqual(model.anchorStartDate, try date(1))
        XCTAssertEqual(model.completedCyclesCount, 0)
    }

    func testFuturePeriodsAreExcludedFromAnalytics() throws {
        let referenceDate = try date(10)
        let settings = settings(lastPeriodStart: try date(1))
        let records = periodRecords([try date(1), try date(20)])

        let snapshot = engine.analytics(
            for: .sixMonths,
            referenceDate: referenceDate,
            settings: settings,
            records: records,
            trackingStartDate: try date(1)
        )

        XCTAssertEqual(snapshot.periodDaysLogged, 1)
    }

    func testPhaseBoundariesAroundFertileWindow() throws {
        let settings = settings(lastPeriodStart: try date(1))

        let bleed = engine.status(for: try date(2), settings: settings)
        let follicular = engine.status(for: try date(10), settings: settings)
        let fertile = engine.status(for: try date(12), settings: settings)
        let luteal = engine.status(for: try date(20), settings: settings)

        XCTAssertEqual(bleed.currentPhase.rawValue, CyclePhase.bleed.rawValue)
        XCTAssertEqual(follicular.currentPhase.rawValue, CyclePhase.follicular.rawValue)
        XCTAssertEqual(fertile.currentPhase.rawValue, CyclePhase.fertileWindow.rawValue)
        XCTAssertTrue(fertile.isCurrentlyInFertileWindow)
        XCTAssertEqual(luteal.currentPhase.rawValue, CyclePhase.luteal.rawValue)
    }

    func testTodayPreservesCalendarPredictionState() throws {
        let settings = settings(lastPeriodStart: try date(1))

        XCTAssertEqual(
            engine.dayState(for: try date(1), today: try date(1), settings: settings, records: [:]),
            .predictedPeriod
        )
        XCTAssertEqual(
            engine.dayState(for: try date(10), today: try date(10), settings: settings, records: [:]),
            .today
        )
        XCTAssertEqual(
            engine.dayState(for: try date(12), today: try date(12), settings: settings, records: [:]),
            .predictedFertile
        )
        XCTAssertEqual(
            engine.dayState(for: try date(17), today: try date(17), settings: settings, records: [:]),
            .ovulation
        )
    }

    func testLoggedPeriodKeepsPriorityOverToday() throws {
        let day = try date(12)
        let settings = settings(lastPeriodStart: try date(1))
        let records = periodRecords([day])

        XCTAssertEqual(
            engine.dayState(for: day, today: day, settings: settings, records: records),
            .loggedPeriod
        )
    }

    private func date(_ day: Int) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: day)))
    }

    private func settings(lastPeriodStart: Date) -> CycleSettings {
        CycleSettings(
            lastPeriodStartDate: lastPeriodStart,
            periodDuration: 6,
            cycleLength: 30,
            isDarkMode: false,
            hapticsEnabled: false,
            faceIDEnabled: false,
            calendarStyle: .bloomNative,
            languageName: "English",
            activeProfileName: "Personal"
        )
    }

    private func periodRecords(_ dates: [Date]) -> [String: DayRecord] {
        var records: [String: DayRecord] = [:]
        for date in dates {
            let key = engine.dayKey(for: date)
            records[key] = DayRecord(
                id: key,
                period: PeriodEntry(flow: .medium, loggedAt: date)
            )
        }
        return records
    }
}
