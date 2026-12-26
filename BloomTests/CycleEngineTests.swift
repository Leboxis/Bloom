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

    func testDefaultPredictionRangesContainTheirEstimates() throws {
        let status = engine.status(
            for: try date(10),
            settings: settings(lastPeriodStart: try date(1)),
            records: [:]
        )

        XCTAssertTrue(status.nextPeriodRange.contains(status.nextPeriodStartDate))
        XCTAssertTrue(status.fertileRange.contains(status.currentFertileStart))
        XCTAssertTrue(status.fertileRange.contains(status.currentFertileEnd))
        XCTAssertTrue(status.ovulationRange.contains(status.estimatedOvulationDate))
        XCTAssertEqual(status.confidence, .low)
    }

    func testDisabledPredictionsAreUnavailable() throws {
        let status = engine.status(
            for: try date(10),
            settings: settings(lastPeriodStart: try date(1)),
            records: [:],
            predictionsEnabled: false
        )

        XCTAssertFalse(status.isPredictionAvailable)
        XCTAssertEqual(status.confidence, .low)
    }

    func testPersonalLutealLengthUpdatesEstimatedOvulation() throws {
        let ovulationDate = try date(15)
        let nextPeriod = try date(1, month: 1, year: 2027)
        let referenceDate = try date(10, month: 1, year: 2027)
        var records = periodRecords([nextPeriod])
        let ovulationKey = engine.dayKey(for: ovulationDate)
        records[ovulationKey] = DayRecord(
            id: ovulationKey,
            ovulation: OvulationEntry(method: .lhTest, loggedAt: ovulationDate)
        )
        let settings = settings(lastPeriodStart: nextPeriod)

        let status = engine.status(
            for: referenceDate,
            settings: settings,
            records: records
        )

        XCTAssertEqual(engine.estimatedLutealLength(from: records, referenceDate: referenceDate), 17)
        XCTAssertEqual(engine.dayKey(for: status.estimatedOvulationDate), "2027-01-14")
    }

    func testCurrentCycleLHEvidenceSetsOvulationRange() throws {
        let periodStart = try date(1, month: 1, year: 2027)
        let ovulationDate = try date(5, month: 1, year: 2027)
        let referenceDate = try date(10, month: 1, year: 2027)
        var records = periodRecords([periodStart])
        let ovulationKey = engine.dayKey(for: ovulationDate)
        records[ovulationKey] = DayRecord(
            id: ovulationKey,
            ovulation: OvulationEntry(method: .lhTest, loggedAt: ovulationDate)
        )

        let status = engine.status(
            for: referenceDate,
            settings: settings(lastPeriodStart: periodStart),
            records: records
        )

        XCTAssertEqual(status.ovulationEvidence?.date, ovulationDate)
        XCTAssertEqual(status.ovulationEvidence?.method, .lhTest)
        XCTAssertEqual(engine.dayKey(for: status.ovulationRange.start), "2027-01-03")
        XCTAssertEqual(engine.dayKey(for: status.ovulationRange.end), "2027-01-07")
        XCTAssertFalse(status.ovulationEvidence?.isClinicalConfirmation ?? true)
        XCTAssertEqual(
            engine.dayState(
                for: try date(4, month: 1, year: 2027),
                today: referenceDate,
                settings: settings(lastPeriodStart: periodStart),
                records: records
            ),
            .predictedFertile
        )
        XCTAssertEqual(
            engine.dayState(
                for: try date(19, month: 1, year: 2027),
                today: referenceDate,
                settings: settings(lastPeriodStart: periodStart),
                records: records
            ),
            .future
        )
    }

    func testRepeatedSymptomInSamePhaseCreatesLocalInsight() throws {
        let settings = settings(lastPeriodStart: try date(1))
        var records: [String: DayRecord] = [:]
        for day in [2, 3] {
            let date = try date(day)
            let key = engine.dayKey(for: date)
            records[key] = DayRecord(
                id: key,
                symptoms: SymptomEntry(symptoms: [.cramps], loggedAt: date)
            )
        }

        let insight = engine.symptomInsight(
            settings: settings,
            records: records,
            referenceDate: try date(10)
        )

        XCTAssertEqual(insight?.symptom, .cramps)
        XCTAssertEqual(insight?.phase, .bleed)
        XCTAssertEqual(insight?.count, 2)

        let prospectiveInsight = engine.symptomInsight(
            settings: settings,
            records: records,
            referenceDate: try date(10),
            symptomStartDate: try date(3)
        )
        XCTAssertNil(prospectiveInsight)
    }

    private func date(_ day: Int, month: Int = 12, year: Int = 2026) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day)))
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
