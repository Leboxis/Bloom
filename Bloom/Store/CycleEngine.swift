import Foundation

struct CycleStatusSnapshot: Sendable {
    let currentPhase: CyclePhase
    let cycleDay: Int
    let cycleLength: Int
    let daysUntilNextPeriod: Int
    let nextPeriodStartDate: Date
    let nextPeriodEndDate: Date
    let currentFertileStart: Date
    let currentFertileEnd: Date
    let isCurrentlyInFertileWindow: Bool
}

struct AnalyticsSnapshot: Sendable {
    let averageCycleLength: Int
    let averagePeriodDuration: Int
    let follicularDuration: Int
    let lutealDuration: Int
    let cyclesTracked: Int?
    let trackingSince: Date
    let hasEnoughCyclesForPredictions: Bool

    let daysUntilNextPeriod: Int
    let nextPeriodStart: Date
    let nextPeriodEnd: Date
    let daysUntilNextFertile: Int
    let nextFertileStart: Date
    let nextFertileEnd: Date

    let mostCommonFlow: FlowIntensity?
    let heavyFlowDays: Int
    let extraHeavyFlowDays: Int
    let periodDaysLogged: Int
    let symptomLogsCount: Int
    let intimacyLogsCount: Int
}

enum CalendarDayVisualState: Equatable, Sendable {
    case normal
    case future
    case loggedPeriod
    case predictedPeriod
    case predictedFertile
    case ovulation
    case today
}

struct CycleEngine {
    let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func dayKey(for date: Date) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 2026,
            components.month ?? 1,
            components.day ?? 1
        )
    }

    func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    func status(for referenceDate: Date, settings: CycleSettings) -> CycleStatusSnapshot {
        let today = startOfDay(referenceDate)
        let anchor = startOfDay(settings.lastPeriodStartDate)
        let cycleLength = max(21, settings.cycleLength)
        let periodDuration = max(2, min(settings.periodDuration, cycleLength - 10))

        let rawDays = calendar.dateComponents([.day], from: anchor, to: today).day ?? 0
        let modDay = ((rawDays % cycleLength) + cycleLength) % cycleLength
        let cycleDay = modDay + 1

        let cycleStartOffset = rawDays - modDay
        let currentCycleStart = calendar.date(byAdding: .day, value: cycleStartOffset, to: anchor) ?? anchor
        let nextPeriodStart = calendar.date(byAdding: .day, value: cycleLength, to: currentCycleStart) ?? today
        let nextPeriodEnd = calendar.date(byAdding: .day, value: periodDuration - 1, to: nextPeriodStart) ?? nextPeriodStart
        let daysUntilNextPeriod = max(0, calendar.dateComponents([.day], from: today, to: nextPeriodStart).day ?? 0)

        // Ovulation ~14 days before next period; fertile window spans ovulation-5 ... ovulation+1
        let ovulationOffset = max(periodDuration + 2, cycleLength - 14)
        let fertileStartOffset = max(periodDuration, ovulationOffset - 5)
        let fertileEndOffset = min(cycleLength - 1, ovulationOffset + 1)

        let fertileStart = calendar.date(byAdding: .day, value: fertileStartOffset, to: currentCycleStart) ?? currentCycleStart
        let fertileEnd = calendar.date(byAdding: .day, value: fertileEndOffset, to: currentCycleStart) ?? currentCycleStart
        let isFertile = (today >= fertileStart && today <= fertileEnd)

        let phase: CyclePhase
        if cycleDay <= periodDuration {
            phase = .bleed
        } else if cycleDay <= ovulationOffset + 1 {
            phase = .follicular
        } else {
            phase = .luteal
        }

        return CycleStatusSnapshot(
            currentPhase: phase,
            cycleDay: cycleDay,
            cycleLength: cycleLength,
            daysUntilNextPeriod: daysUntilNextPeriod,
            nextPeriodStartDate: nextPeriodStart,
            nextPeriodEndDate: nextPeriodEnd,
            currentFertileStart: fertileStart,
            currentFertileEnd: fertileEnd,
            isCurrentlyInFertileWindow: isFertile
        )
    }

    func dayState(
        for date: Date,
        today referenceDate: Date,
        settings: CycleSettings,
        records: [String: DayRecord],
        highlightOvulation: Bool = false
    ) -> CalendarDayVisualState {
        let day = startOfDay(date)
        let today = startOfDay(referenceDate)
        let key = dayKey(for: day)

        if records[key]?.period != nil {
            return .loggedPeriod
        }

        if day == today {
            return .today
        }

        let anchor = startOfDay(settings.lastPeriodStartDate)
        let cycleLength = max(21, settings.cycleLength)
        let periodDuration = max(2, min(settings.periodDuration, cycleLength - 10))
        let diff = calendar.dateComponents([.day], from: anchor, to: day).day ?? 0

        if diff >= 0 {
            let dayInCycle = (diff % cycleLength) + 1
            let ovulationDay = max(periodDuration + 2, cycleLength - 14) + 1
            let fertileStart = max(periodDuration + 1, ovulationDay - 5)
            let fertileEnd = min(cycleLength, ovulationDay + 1)

            // Predicted future period
            if day > today && dayInCycle <= periodDuration {
                return .predictedPeriod
            }

            if highlightOvulation && dayInCycle == ovulationDay {
                return .ovulation
            }

            if dayInCycle >= fertileStart && dayInCycle <= fertileEnd {
                return .predictedFertile
            }
        }

        return day > today ? .future : .normal
    }

    func analytics(
        for range: AnalyticsTimeRange,
        referenceDate: Date,
        settings: CycleSettings,
        records: [String: DayRecord],
        trackingStartDate: Date
    ) -> AnalyticsSnapshot {
        let today = startOfDay(referenceDate)
        let cutoff = calendar.date(byAdding: .month, value: -range.monthCount, to: today) ?? today

        let filteredRecords = records.values.filter { record in
            guard let date = dateFromKey(record.id) else { return false }
            return date >= cutoff
        }

        let periodRecords = filteredRecords.compactMap(\.period)
        let periodDaysLogged = periodRecords.count
        let symptomLogsCount = filteredRecords.filter { $0.symptoms != nil }.count
        let intimacyLogsCount = filteredRecords.filter { $0.intimacy != nil }.count

        let heavyFlowDays = periodRecords.filter { $0.flow == .heavy }.count
        let extraHeavyFlowDays = periodRecords.filter { $0.flow == .extraHeavy }.count

        var flowCounts: [FlowIntensity: Int] = [:]
        for entry in periodRecords where entry.flow != .ratherNotSay {
            flowCounts[entry.flow, default: 0] += 1
        }
        let mostCommonFlow = flowCounts.max(by: { $0.value < $1.value })?.key

        // Count distinct period clusters to estimate completed cycles
        let sortedPeriodDates = filteredRecords
            .filter { $0.period != nil }
            .compactMap { dateFromKey($0.id) }
            .sorted()

        var clusterStarts: [Date] = []
        for date in sortedPeriodDates {
            if let last = clusterStarts.last,
               let gap = calendar.dateComponents([.day], from: last, to: date).day,
               gap <= 10 {
                continue
            }
            clusterStarts.append(date)
        }

        let completedCycles = max(0, clusterStarts.count - 1)
        let cyclesTracked: Int? = completedCycles > 0 ? completedCycles : nil

        let avgCycle = settings.cycleLength
        let avgPeriod = settings.periodDuration
        let luteal = 13
        let follicular = max(1, avgCycle - avgPeriod - luteal)

        let statusSnapshot = status(for: today, settings: settings)
        let daysUntilFertile: Int
        let nextFertileStart: Date
        let nextFertileEnd: Date

        if statusSnapshot.isCurrentlyInFertileWindow {
            daysUntilFertile = 0
            nextFertileStart = statusSnapshot.currentFertileStart
            nextFertileEnd = statusSnapshot.currentFertileEnd
        } else if today < statusSnapshot.currentFertileStart {
            daysUntilFertile = calendar.dateComponents([.day], from: today, to: statusSnapshot.currentFertileStart).day ?? 0
            nextFertileStart = statusSnapshot.currentFertileStart
            nextFertileEnd = statusSnapshot.currentFertileEnd
        } else {
            nextFertileStart = calendar.date(byAdding: .day, value: avgCycle, to: statusSnapshot.currentFertileStart) ?? statusSnapshot.currentFertileStart
            nextFertileEnd = calendar.date(byAdding: .day, value: avgCycle, to: statusSnapshot.currentFertileEnd) ?? statusSnapshot.currentFertileEnd
            daysUntilFertile = max(0, calendar.dateComponents([.day], from: today, to: nextFertileStart).day ?? 0)
        }

        return AnalyticsSnapshot(
            averageCycleLength: avgCycle,
            averagePeriodDuration: avgPeriod,
            follicularDuration: follicular,
            lutealDuration: luteal,
            cyclesTracked: cyclesTracked,
            trackingSince: trackingStartDate,
            hasEnoughCyclesForPredictions: completedCycles >= 3,
            daysUntilNextPeriod: statusSnapshot.daysUntilNextPeriod,
            nextPeriodStart: statusSnapshot.nextPeriodStartDate,
            nextPeriodEnd: statusSnapshot.nextPeriodEndDate,
            daysUntilNextFertile: daysUntilFertile,
            nextFertileStart: nextFertileStart,
            nextFertileEnd: nextFertileEnd,
            mostCommonFlow: mostCommonFlow,
            heavyFlowDays: heavyFlowDays,
            extraHeavyFlowDays: extraHeavyFlowDays,
            periodDaysLogged: periodDaysLogged,
            symptomLogsCount: symptomLogsCount,
            intimacyLogsCount: intimacyLogsCount
        )
    }

    func dateFromKey(_ key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}
