import Foundation

struct CyclePredictionModel: Sendable {
    let anchorStartDate: Date
    let effectiveCycleLength: Int
    let effectivePeriodDuration: Int
    let completedCyclesCount: Int
    let minCycleLength: Int?
    let maxCycleLength: Int?
    let standardDeviation: Double
    let isIrregular: Bool
    let isUsingPersonalHistory: Bool
}

struct CycleStatusSnapshot: Sendable {
    let currentPhase: CyclePhase
    let cycleDay: Int
    let cycleLength: Int
    let daysUntilNextPeriod: Int
    let nextPeriodStartDate: Date
    let nextPeriodEndDate: Date
    let currentFertileStart: Date
    let currentFertileEnd: Date
    let estimatedOvulationDate: Date
    let isCurrentlyInFertileWindow: Bool
    let isIrregularCycle: Bool
    let completedCyclesCount: Int
    let minCycleLength: Int?
    let maxCycleLength: Int?
}

struct AnalyticsSnapshot: Sendable {
    let averageCycleLength: Int
    let averagePeriodDuration: Int
    let follicularDuration: Int
    let lutealDuration: Int
    let cyclesTracked: Int?
    let trackingSince: Date
    let hasEnoughCyclesForPredictions: Bool
    let isIrregularCycle: Bool
    let minCycleLength: Int?
    let maxCycleLength: Int?

    let daysUntilNextPeriod: Int
    let nextPeriodStart: Date
    let nextPeriodEnd: Date
    let daysUntilNextFertile: Int
    let nextFertileStart: Date
    let nextFertileEnd: Date
    let estimatedOvulationDate: Date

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

    /// Extracts distinct period episodes `(startDate, durationDays)` sorted oldest -> newest.
    func extractPeriodClusters(from records: [String: DayRecord], maxMonthsBack: Int = 12, referenceDate: Date) -> [(start: Date, duration: Int)] {
        let today = startOfDay(referenceDate)
        let cutoff = calendar.date(byAdding: .month, value: -maxMonthsBack, to: today) ?? today
        let sortedDates = records.values
            .filter { $0.period != nil }
            .compactMap { dateFromKey($0.id) }
            .map { startOfDay($0) }
            .filter { $0 >= cutoff && $0 <= today }
            .sorted()

        var clusters: [(start: Date, end: Date)] = []
        for date in sortedDates {
            if var last = clusters.last,
               let gap = calendar.dateComponents([.day], from: last.end, to: date).day,
               gap <= 3 {
                last.end = date
                clusters[clusters.count - 1] = last
            } else {
                clusters.append((start: date, end: date))
            }
        }

        return clusters.map { cluster in
            let days = (calendar.dateComponents([.day], from: cluster.start, to: cluster.end).day ?? 0) + 1
            return (start: cluster.start, duration: max(1, min(14, days)))
        }
    }

    /// Builds an adaptive prediction model from up to 12 months of logged history (and adapts to irregular cycles).
    func predictionModel(
        referenceDate: Date,
        settings: CycleSettings,
        records: [String: DayRecord]
    ) -> CyclePredictionModel {
        let clusters = extractPeriodClusters(from: records, maxMonthsBack: 12, referenceDate: referenceDate)

        var cycleLengths: [Int] = []
        if clusters.count >= 2 {
            for idx in 1..<clusters.count {
                let diff = calendar.dateComponents([.day], from: clusters[idx - 1].start, to: clusters[idx].start).day ?? 0
                if diff >= 15 && diff <= 65 {
                    cycleLengths.append(diff)
                }
            }
        }

        let loggedAnchor = clusters.last?.start
        let settingsAnchor = startOfDay(settings.lastPeriodStartDate)
        let anchor = loggedAnchor.map { max($0, settingsAnchor) } ?? settingsAnchor
        let completedCount = cycleLengths.count

        guard completedCount >= 1 else {
            return CyclePredictionModel(
                anchorStartDate: anchor,
                effectiveCycleLength: max(21, settings.cycleLength),
                effectivePeriodDuration: max(2, min(settings.periodDuration, 14)),
                completedCyclesCount: 0,
                minCycleLength: nil,
                maxCycleLength: nil,
                standardDeviation: 0,
                isIrregular: false,
                isUsingPersonalHistory: false
            )
        }

        // Recency-weighted average so irregular/shifting cycles adapt smoothly
        var weightedSum = 0.0
        var totalWeight = 0.0
        for (index, length) in cycleLengths.enumerated() {
            let weight = Double(index + 1)
            weightedSum += Double(length) * weight
            totalWeight += weight
        }
        let weightedCycle = Int((weightedSum / max(1, totalWeight)).rounded())

        let mean = Double(cycleLengths.reduce(0, +)) / Double(completedCount)
        let variance = cycleLengths.reduce(0.0) { $0 + pow(Double($1) - mean, 2) } / Double(completedCount)
        let stdDev = sqrt(variance)
        let minLen = cycleLengths.min() ?? weightedCycle
        let maxLen = cycleLengths.max() ?? weightedCycle
        let isIrregular = completedCount >= 2 && ((maxLen - minLen) >= 7 || stdDev >= 3.0)

        let avgPeriod = Int((Double(clusters.map(\.duration).reduce(0, +)) / Double(clusters.count)).rounded())

        // Blend manual baseline if fewer than 3 completed cycles, switch fully to personal history at 3+
        let finalCycleLength: Int
        let finalPeriodDuration: Int
        if completedCount >= 3 {
            finalCycleLength = max(21, min(60, weightedCycle))
            finalPeriodDuration = max(2, min(12, avgPeriod))
        } else {
            let blended = (Double(weightedCycle) * 0.65) + (Double(settings.cycleLength) * 0.35)
            finalCycleLength = max(21, min(60, Int(blended.rounded())))
            finalPeriodDuration = max(2, min(12, avgPeriod))
        }

        return CyclePredictionModel(
            anchorStartDate: anchor,
            effectiveCycleLength: finalCycleLength,
            effectivePeriodDuration: finalPeriodDuration,
            completedCyclesCount: completedCount,
            minCycleLength: minLen,
            maxCycleLength: maxLen,
            standardDeviation: stdDev,
            isIrregular: isIrregular,
            isUsingPersonalHistory: completedCount >= 3
        )
    }

    func status(
        for referenceDate: Date,
        settings: CycleSettings,
        records: [String: DayRecord] = [:]
    ) -> CycleStatusSnapshot {
        let model = predictionModel(referenceDate: referenceDate, settings: settings, records: records)
        let today = startOfDay(referenceDate)
        let anchor = model.anchorStartDate
        let cycleLength = model.effectiveCycleLength
        let periodDuration = max(2, min(model.effectivePeriodDuration, cycleLength - 10))

        let rawDays = calendar.dateComponents([.day], from: anchor, to: today).day ?? 0
        let modDay = ((rawDays % cycleLength) + cycleLength) % cycleLength
        let cycleDay = modDay + 1

        let cycleStartOffset = rawDays - modDay
        let currentCycleStart = calendar.date(byAdding: .day, value: cycleStartOffset, to: anchor) ?? anchor
        let nextPeriodStart = calendar.date(byAdding: .day, value: cycleLength, to: currentCycleStart) ?? today
        let nextPeriodEnd = calendar.date(byAdding: .day, value: periodDuration - 1, to: nextPeriodStart) ?? nextPeriodStart
        let daysUntilNextPeriod = max(0, calendar.dateComponents([.day], from: today, to: nextPeriodStart).day ?? 0)

        // Ovulation ~14 days before next period; widen fertile window slightly if cycles are irregular
        let ovulationOffset = max(periodDuration + 2, cycleLength - 14)
        let irregularPadding = model.isIrregular ? 1 : 0
        let fertileStartOffset = max(periodDuration, ovulationOffset - 5 - irregularPadding)
        let fertileEndOffset = min(cycleLength - 1, ovulationOffset + 1 + irregularPadding)

        let ovulationDate = calendar.date(byAdding: .day, value: ovulationOffset, to: currentCycleStart) ?? currentCycleStart
        let fertileStart = calendar.date(byAdding: .day, value: fertileStartOffset, to: currentCycleStart) ?? currentCycleStart
        let fertileEnd = calendar.date(byAdding: .day, value: fertileEndOffset, to: currentCycleStart) ?? currentCycleStart
        let isFertile = (today >= fertileStart && today <= fertileEnd)

        let phase: CyclePhase
        if cycleDay <= periodDuration {
            phase = .bleed
        } else if isFertile {
            phase = .fertileWindow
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
            estimatedOvulationDate: ovulationDate,
            isCurrentlyInFertileWindow: isFertile,
            isIrregularCycle: model.isIrregular,
            completedCyclesCount: model.completedCyclesCount,
            minCycleLength: model.minCycleLength,
            maxCycleLength: model.maxCycleLength
        )
    }

    func dayState(
        for date: Date,
        today referenceDate: Date,
        settings: CycleSettings,
        records: [String: DayRecord],
        highlightOvulation: Bool = true
    ) -> CalendarDayVisualState {
        let day = startOfDay(date)
        let today = startOfDay(referenceDate)
        let key = dayKey(for: day)

        if records[key]?.period != nil {
            return .loggedPeriod
        }

        let model = predictionModel(referenceDate: referenceDate, settings: settings, records: records)
        let anchor = model.anchorStartDate
        let cycleLength = model.effectiveCycleLength
        let periodDuration = max(2, min(model.effectivePeriodDuration, cycleLength - 10))
        let diff = calendar.dateComponents([.day], from: anchor, to: day).day ?? 0

        if diff >= 0 {
            let dayInCycle = (diff % cycleLength) + 1
            let ovulationDay = max(periodDuration + 2, cycleLength - 14) + 1
            let irregularPadding = model.isIrregular ? 1 : 0
            let fertileStart = max(periodDuration + 1, ovulationDay - 5 - irregularPadding)
            let fertileEnd = min(cycleLength, ovulationDay + 1 + irregularPadding)

            if day >= today && dayInCycle <= periodDuration {
                return .predictedPeriod
            }

            if highlightOvulation && dayInCycle == ovulationDay {
                return .ovulation
            }

            if dayInCycle >= fertileStart && dayInCycle <= fertileEnd {
                return .predictedFertile
            }
        }

        if day > today {
            return .future
        }
        return day == today ? .today : .normal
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
            return date >= cutoff && date <= today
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

        let model = predictionModel(referenceDate: today, settings: settings, records: records)
        let avgCycle = model.effectiveCycleLength
        let avgPeriod = model.effectivePeriodDuration
        let luteal = 14
        let follicular = max(1, avgCycle - avgPeriod - luteal)

        let statusSnapshot = status(for: today, settings: settings, records: records)
        let daysUntilFertile: Int
        let nextFertileStart: Date
        let nextFertileEnd: Date
        let ovulationDate: Date

        if statusSnapshot.isCurrentlyInFertileWindow {
            daysUntilFertile = 0
            nextFertileStart = statusSnapshot.currentFertileStart
            nextFertileEnd = statusSnapshot.currentFertileEnd
            ovulationDate = statusSnapshot.estimatedOvulationDate
        } else if today < statusSnapshot.currentFertileStart {
            daysUntilFertile = calendar.dateComponents([.day], from: today, to: statusSnapshot.currentFertileStart).day ?? 0
            nextFertileStart = statusSnapshot.currentFertileStart
            nextFertileEnd = statusSnapshot.currentFertileEnd
            ovulationDate = statusSnapshot.estimatedOvulationDate
        } else {
            nextFertileStart = calendar.date(byAdding: .day, value: avgCycle, to: statusSnapshot.currentFertileStart) ?? statusSnapshot.currentFertileStart
            nextFertileEnd = calendar.date(byAdding: .day, value: avgCycle, to: statusSnapshot.currentFertileEnd) ?? statusSnapshot.currentFertileEnd
            ovulationDate = calendar.date(byAdding: .day, value: avgCycle, to: statusSnapshot.estimatedOvulationDate) ?? statusSnapshot.estimatedOvulationDate
            daysUntilFertile = max(0, calendar.dateComponents([.day], from: today, to: nextFertileStart).day ?? 0)
        }

        return AnalyticsSnapshot(
            averageCycleLength: avgCycle,
            averagePeriodDuration: avgPeriod,
            follicularDuration: follicular,
            lutealDuration: luteal,
            cyclesTracked: model.completedCyclesCount > 0 ? model.completedCyclesCount : nil,
            trackingSince: trackingStartDate,
            hasEnoughCyclesForPredictions: model.completedCyclesCount >= 3,
            isIrregularCycle: model.isIrregular,
            minCycleLength: model.minCycleLength,
            maxCycleLength: model.maxCycleLength,
            daysUntilNextPeriod: statusSnapshot.daysUntilNextPeriod,
            nextPeriodStart: statusSnapshot.nextPeriodStartDate,
            nextPeriodEnd: statusSnapshot.nextPeriodEndDate,
            daysUntilNextFertile: daysUntilFertile,
            nextFertileStart: nextFertileStart,
            nextFertileEnd: nextFertileEnd,
            estimatedOvulationDate: ovulationDate,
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
