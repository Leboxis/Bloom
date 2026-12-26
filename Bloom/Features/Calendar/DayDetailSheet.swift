import SwiftUI

struct DayDetailSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let date: Date

    @State private var activeLogSheet: LogAction?

    enum LogAction: Identifiable {
        case period, intimacy, symptoms, note, ovulation
        var id: Int { hashValue }
    }

    private var lang: AppLanguage { store.language }

    var body: some View {
        let record = store.record(for: date)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    CircularActionButton(
                        systemImage: "xmark",
                        accessibilityLabel: L10n.t("Close", fr: "Fermer", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                    InfoButton(content: EvidenceTopic.prediction.content(lang: lang))
                }
                .padding(.top, 8)

                Text(L10n.formatFullDate(date, lang: lang))
                    .font(BloomTypography.modalHeader)
                    .foregroundStyle(BloomColors.textPrimary)

                // Logged entries summary
                VStack(alignment: .leading, spacing: 12) {
                    if !record.hasAnyLog {
                        Text(L10n.t("Nothing logged for this day yet.", fr: "Aucune donnée enregistrée pour ce jour.", lang: lang))
                            .font(BloomTypography.bodySmall)
                            .foregroundStyle(BloomColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .bloomCard(cornerRadius: BloomGeometry.rowRadius)
                    } else {
                        if let period = record.period {
                            summaryRow(
                                icon: "drop.fill",
                                accent: BloomColors.accentBleed,
                                title: "\(L10n.t("Period", fr: "Règles", lang: lang)) · \(period.flow.localizedTitle(lang: lang))",
                                subtitle: period.notes.isEmpty ? nil : period.notes
                            )
                        }
                        if let ovulation = record.ovulation {
                            summaryRow(
                                icon: "circle.dashed",
                                accent: BloomColors.accentInfo,
                                title: "\(L10n.t("Ovulation", fr: "Ovulation", lang: lang)) · \(ovulation.method.localizedTitle(lang: lang))",
                                subtitle: ovulation.notes.isEmpty ? nil : ovulation.notes
                            )
                        }
                        if let intimacy = record.intimacy {
                            let detail = intimacy.experiencedPain
                                ? "\(intimacy.protection.localizedTitle(lang: lang)) · \(L10n.t("Experienced Pain", fr: "Douleur ressentie", lang: lang))"
                                : intimacy.protection.localizedTitle(lang: lang)
                            summaryRow(
                                icon: "heart.fill",
                                accent: BloomColors.accentIntimacy,
                                title: "\(L10n.t("Intimacy", fr: "Intimité", lang: lang)) · \(detail)",
                                subtitle: intimacy.notes.isEmpty ? nil : intimacy.notes
                            )
                        }
                        if let symptoms = record.symptoms {
                            summaryRow(
                                icon: "list.clipboard.fill",
                                accent: BloomColors.accentInfo,
                                title: L10n.t("Symptoms (\(symptoms.symptoms.count))", fr: "Symptômes (\(symptoms.symptoms.count))", lang: lang),
                                subtitle: symptoms.symptoms.map { $0.localizedTitle(lang: lang) }.joined(separator: ", ")
                            )
                        }
                        ForEach(record.notes) { note in
                            summaryRow(
                                icon: "doc.text.fill",
                                accent: BloomColors.accentNote,
                                title: L10n.t("Note", fr: "Note", lang: lang),
                                subtitle: note.text
                            )
                        }
                    }
                }

                // Quick log actions for this date
                VStack(alignment: .leading, spacing: 10) {
                    Text(L10n.t("Log for this day", fr: "Enregistrer pour ce jour", lang: lang))
                        .font(BloomTypography.sectionTitle)
                        .foregroundStyle(BloomColors.textPrimary)

                    HStack(spacing: 10) {
                        quickButton(L10n.t("Period", fr: "Règles", lang: lang), icon: "drop.fill", color: BloomColors.accentBleed) {
                            activeLogSheet = .period
                        }
                        quickButton(L10n.t("Intimacy", fr: "Intimité", lang: lang), icon: "heart.fill", color: BloomColors.accentIntimacy) {
                            activeLogSheet = .intimacy
                        }
                    }

                    HStack(spacing: 10) {
                        quickButton(L10n.t("Symptoms", fr: "Symptômes", lang: lang), icon: "list.clipboard.fill", color: BloomColors.accentInfo) {
                            activeLogSheet = .symptoms
                        }
                        quickButton(L10n.t("Note", fr: "Note", lang: lang), icon: "doc.text.fill", color: BloomColors.accentNote) {
                            activeLogSheet = .note
                        }
                    }

                    quickButton(L10n.t("Ovulation", fr: "Ovulation", lang: lang), icon: "circle.dashed", color: BloomColors.accentInfo) {
                        activeLogSheet = .ovulation
                    }
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .bloomCanvasBackground()
        .sheet(item: $activeLogSheet) { action in
            switch action {
            case .period: LogPeriodSheet(targetDate: date)
            case .intimacy: LogIntimacySheet(targetDate: date)
            case .symptoms: LogSymptomsSheet(targetDate: date)
            case .note: LogNoteSheet(targetDate: date)
            case .ovulation: LogOvulationSheet(targetDate: date)
            }
        }
    }

    private func summaryRow(icon: String, accent: Color, title: String, subtitle: String?) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadgeView(systemImage: icon, color: accent)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(BloomColors.textPrimary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(BloomTypography.bodySmall)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            Spacer()
        }
        .padding(14)
        .bloomCard(cornerRadius: BloomGeometry.rowRadius)
    }

    private func quickButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .bloomCard(cornerRadius: BloomGeometry.chipRadius)
        }
        .buttonStyle(.plain)
    }
}

/// Dedicated sheet to quickly enter past period dates (3+ recent cycles or up to 12 months).
struct PastPeriodsSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var startDate: Date = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    @State private var displayedMonth: Date = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
    @State private var duration: Int = CycleEngine.globalAveragePeriodDuration
    @State private var flow: FlowIntensity = .medium
    @State private var hasInitializedDuration = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var lang: AppLanguage { store.language }

    private var isoCalendar: Calendar {
        var cal = store.engine.calendar
        cal.firstWeekday = 2 // Monday
        return cal
    }

    private var selectedDates: [Date] {
        store.engine.periodDateRange(startingAt: startDate, duration: duration, cappedAt: store.today)
    }

    private var selectedDateSet: Set<Date> {
        Set(selectedDates)
    }

    private var canGoToNextMonth: Bool {
        guard let next = isoCalendar.date(byAdding: .month, value: 1, to: monthStart(for: displayedMonth)) else {
            return false
        }
        return next <= monthStart(for: store.today)
    }

    var body: some View {
        let clusters = store.engine.extractPeriodClusters(from: store.records, maxMonthsBack: 12, referenceDate: store.today)
        let activeRange = selectedDates

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    CircularActionButton(
                        systemImage: "xmark",
                        accessibilityLabel: L10n.t("Close", fr: "Fermer", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                }
                .padding(.top, 8)

                Text(L10n.t("Past Cycles", fr: "Cycles passés", lang: lang))
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                Text(L10n.t(
                    "Record at least your last 3 cycles (ideally up to 12 months) so Bloom can adapt to both regular and irregular cycles.",
                    fr: "Enregistrez au moins vos 3 derniers cycles (voire les 12 derniers mois) afin que Bloom adapte précisément vos prévisions, même en cas de cycles irréguliers.",
                    lang: lang
                ))
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)

                // Interactive month calendar card with auto-selected period range
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(L10n.t("Tap start day", fr: "Touchez le 1er jour", lang: lang))
                            .font(BloomTypography.caption)
                            .foregroundStyle(BloomColors.textSecondary)

                        Spacer()

                        if let first = activeRange.first, let last = activeRange.last {
                            Text("\(L10n.formatDayMonth(first, lang: lang)) – \(L10n.formatDayMonth(last, lang: lang))")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(BloomColors.accentBleed)
                        }
                    }

                    HStack {
                        Button {
                            shiftMonth(by: -1)
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(BloomColors.textPrimary)
                                .frame(width: 34, height: 34)
                                .background(BloomColors.bgCardSecondary, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.t("Previous month", fr: "Mois précédent", lang: lang))

                        Spacer()

                        Text(L10n.formatMonthYear(displayedMonth, lang: lang))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(BloomColors.textPrimary)

                        Spacer()

                        Button {
                            shiftMonth(by: 1)
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(canGoToNextMonth ? BloomColors.textPrimary : BloomColors.textTertiary)
                                .frame(width: 34, height: 34)
                                .background(BloomColors.bgCardSecondary, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(!canGoToNextMonth)
                        .accessibilityLabel(L10n.t("Next month", fr: "Mois suivant", lang: lang))
                    }

                    monthGridView
                }
                .padding(16)
                .bloomCard(cornerRadius: BloomGeometry.ctaRadius)

                // Duration stepper
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(L10n.t("Duration", fr: "Durée des règles", lang: lang))
                            .font(BloomTypography.caption)
                            .foregroundStyle(BloomColors.textSecondary)
                        Text(L10n.t("\(duration) days", fr: "\(duration) jours", lang: lang))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(BloomColors.textPrimary)
                    }
                    Spacer()
                    Stepper("", value: $duration, in: 1...14)
                        .labelsHidden()
                }
                .padding(16)
                .bloomCard(cornerRadius: BloomGeometry.ctaRadius)

                PrimaryCTAButton(
                    title: L10n.t("Add This Period", fr: "Ajouter ces règles", lang: lang),
                    isDisabled: activeRange.isEmpty
                ) {
                    store.logPeriodRange(startDate: startDate, duration: activeRange.count, flow: flow)
                    if let previous = store.engine.calendar.date(byAdding: .day, value: -store.settings.cycleLength, to: startDate) {
                        let normalized = store.engine.startOfDay(previous)
                        startDate = normalized
                        displayedMonth = monthStart(for: normalized)
                    }
                }

                if !clusters.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.t("Recorded periods (last 12 months)", fr: "Règles enregistrées (12 derniers mois)", lang: lang))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(BloomColors.textPrimary)

                        ForEach(Array(clusters.reversed().enumerated()), id: \.offset) { _, cluster in
                            HStack {
                                Circle()
                                    .fill(BloomColors.accentBleed)
                                    .frame(width: 8, height: 8)
                                Text(L10n.formatFullDate(cluster.start, lang: lang))
                                    .font(BloomTypography.bodySmall)
                                    .foregroundStyle(BloomColors.textPrimary)
                                Spacer()
                                Text(L10n.t("\(cluster.duration) days", fr: "\(cluster.duration) j", lang: lang))
                                    .font(BloomTypography.caption)
                                    .foregroundStyle(BloomColors.textSecondary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .bloomCard(cornerRadius: BloomGeometry.chipRadius)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 32)
        }
        .bloomCanvasBackground()
        .onAppear {
            guard !hasInitializedDuration else { return }
            hasInitializedDuration = true
            duration = store.engine.defaultPastPeriodDuration(from: store.records, referenceDate: store.today)
            let normalizedStart = store.engine.startOfDay(startDate)
            startDate = min(normalizedStart, store.today)
            displayedMonth = monthStart(for: startDate)
        }
    }

    private var monthGridView: some View {
        let weekdays = L10n.weekdaySymbols(lang: lang)
        let days = daysForMonth(displayedMonth)
        let selected = selectedDateSet

        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(weekdays.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(BloomTypography.micro)
                    .foregroundStyle(BloomColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 2)
            }

            ForEach(Array(days.enumerated()), id: \.offset) { _, maybeDate in
                if let date = maybeDate {
                    let normalized = store.engine.startOfDay(date)
                    let isFuture = normalized > store.today
                    let isSelected = selected.contains(normalized)
                    let isAlreadyLogged = store.record(for: normalized).period != nil
                    let dayNumber = isoCalendar.component(.day, from: normalized)

                    Button {
                        startDate = normalized
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    } label: {
                        ZStack {
                            if isSelected {
                                Circle()
                                    .fill(BloomColors.accentBleed)
                            } else if isAlreadyLogged {
                                Circle()
                                    .fill(BloomColors.accentBleed.opacity(0.18))
                            }

                            Text("\(dayNumber)")
                                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                                .foregroundStyle(
                                    isSelected
                                        ? Color.white
                                        : (isFuture ? BloomColors.textTertiary : BloomColors.textPrimary)
                                )
                        }
                        .frame(width: 34, height: 34)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(isFuture)
                    .accessibilityLabel(L10n.formatFullDate(normalized, lang: lang))
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                } else {
                    Color.clear
                        .frame(height: 34)
                }
            }
        }
    }

    private func monthStart(for date: Date) -> Date {
        let comps = isoCalendar.dateComponents([.year, .month], from: date)
        return isoCalendar.date(from: comps) ?? store.engine.startOfDay(date)
    }

    private func shiftMonth(by value: Int) {
        guard let next = isoCalendar.date(byAdding: .month, value: value, to: monthStart(for: displayedMonth)) else {
            return
        }
        if value > 0 && next > monthStart(for: store.today) { return }
        displayedMonth = next
        HapticManager.selection(enabled: store.settings.hapticsEnabled)
    }

    private func daysForMonth(_ monthDate: Date) -> [Date?] {
        let start = monthStart(for: monthDate)
        guard let dayRange = isoCalendar.range(of: .day, in: .month, for: start) else { return [] }
        let weekday = isoCalendar.component(.weekday, from: start)
        let leadingBlanks = (weekday + 5) % 7
        var cells: [Date?] = Array(repeating: nil, count: leadingBlanks)
        for day in dayRange {
            if let date = isoCalendar.date(byAdding: .day, value: day - 1, to: start) {
                cells.append(date)
            }
        }
        return cells
    }
}
