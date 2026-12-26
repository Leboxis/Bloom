import SwiftUI

struct BloomCalendarView: View {
    @Environment(CycleStore.self) private var store

    @State private var selectedDate: SelectedDateWrapper?
    @State private var showingPastPeriods = false
    @State private var hasScrolledToToday = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var lang: AppLanguage { store.language }

    private var months: [CalendarMonthDescriptor] {
        CalendarMonthDescriptor.generateMonths(
            around: store.today,
            pastMonths: 12,
            futureMonths: 12,
            calendar: store.engine.calendar
        )
    }

    private var currentMonthID: String {
        let comps = store.engine.calendar.dateComponents([.year, .month], from: store.today)
        return String(format: "%04d-%02d", comps.year ?? 2026, comps.month ?? 1)
    }

    var body: some View {
        let status = store.currentStatus

        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 32) {
                    // Recommendation / irregular cycle status card
                    predictionInfoCard(status: status)

                    ForEach(months) { month in
                        monthSection(month)
                            .id(month.id)
                    }
                }
                .padding(.horizontal, BloomGeometry.horizontalPadding)
                .padding(.top, 114) // Space for floating legend pill
                .padding(.bottom, 40)
            }
            .background(BloomColors.bgCanvas.ignoresSafeArea())
            .overlay(alignment: .top) {
                floatingLegendPill
                    .padding(.horizontal, BloomGeometry.horizontalPadding)
                    .padding(.top, 8)
            }
            .onAppear {
                guard !hasScrolledToToday else { return }
                hasScrolledToToday = true
                proxy.scrollTo(currentMonthID, anchor: .top)
            }
        }
        .sheet(item: $selectedDate) { wrapper in
            DayDetailSheet(date: wrapper.date)
        }
        .sheet(isPresented: $showingPastPeriods) {
            PastPeriodsSheet()
        }
    }

    // MARK: - Prediction Info / Past Cycles Card

    private func predictionInfoCard(status: CycleStatusSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: status.isIrregularCycle ? "waveform.path.ecg" : "sparkles")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(status.isIrregularCycle ? BloomColors.accentLuteal : BloomColors.accentFertile)

                Text(
                    status.isIrregularCycle
                        ? L10n.t("Irregular cycles detected · Adaptive predictions", fr: "Cycles irréguliers détectés · Prévisions adaptatives", lang: lang)
                        : (status.completedCyclesCount >= 3
                            ? L10n.t("Personalized predictions (\(status.completedCyclesCount) cycles)", fr: "Prévisions personnalisées (\(status.completedCyclesCount) cycles)", lang: lang)
                            : L10n.t("Add 3+ past cycles (up to 12 months)", fr: "Ajoutez vos 3+ derniers cycles (jusqu’à 12 mois)", lang: lang))
                )
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(BloomColors.textPrimary)

                Spacer()
            }

            if status.isIrregularCycle, let minC = status.minCycleLength, let maxC = status.maxCycleLength {
                Text(L10n.t(
                    "Your cycles vary between \(minC) and \(maxC) days. Bloom widens your predicted fertile window to adapt.",
                    fr: "Vos cycles varient entre \(minC) et \(maxC) jours. Bloom élargit la fenêtre de fertilité prévue pour s’adapter.",
                    lang: lang
                ))
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(2)
            } else if status.completedCyclesCount < 3 {
                Text(L10n.t(
                    "Recording at least 3 recent cycles (ideally 12 months) improves period, ovulation, and fertility predictions.",
                    fr: "Enregistrer au moins les 3 derniers cycles (idéalement 12 mois) affine les prévisions de règles, d’ovulation et de fertilité.",
                    lang: lang
                ))
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(2)
            }

            Button {
                HapticManager.impact(.light, enabled: store.settings.hapticsEnabled)
                showingPastPeriods = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 13))
                    Text(L10n.t("Log past period dates", fr: "Saisir des règles passées", lang: lang))
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(BloomColors.accentBleed)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .bloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCard)
    }

    // MARK: - Floating Translucent Legend Pill

    private var floatingLegendPill: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                legendItem(label: L10n.t("Period", fr: "Règles", lang: lang)) {
                    Circle()
                        .fill(BloomColors.accentBleed)
                        .frame(width: 8, height: 8)
                }
                legendItem(label: L10n.t("Fertile", fr: "Fertilité", lang: lang)) {
                    Circle()
                        .stroke(BloomColors.accentFertile, style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                        .frame(width: 9, height: 9)
                }
                legendItem(label: L10n.t("Ovulation", fr: "Ovulation", lang: lang)) {
                    Circle()
                        .stroke(BloomColors.accentInfo, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [0.1, 3.2]))
                        .frame(width: 10, height: 10)
                }
            }
            HStack(spacing: 12) {
                legendItem(label: L10n.t("Predicted", fr: "Prévues", lang: lang)) {
                    Circle()
                        .stroke(BloomColors.accentBleed, style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                        .frame(width: 9, height: 9)
                }
                legendItem(label: L10n.t("Logged", fr: "Noté", lang: lang)) {
                    Circle()
                        .fill(BloomColors.textPrimary)
                        .frame(width: 7, height: 7)
                }
                legendItem(label: L10n.t("Intimacy", fr: "Intimité", lang: lang)) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(BloomColors.accentIntimacy)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(BloomColors.borderSubtle, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func legendItem<Icon: View>(label: String, @ViewBuilder icon: () -> Icon) -> some View {
        HStack(spacing: 5) {
            icon()
            Text(label)
                .font(.system(size: 11.5))
                .foregroundStyle(BloomColors.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Month Grid

    private func monthSection(_ month: CalendarMonthDescriptor) -> some View {
        let weekdays = L10n.weekdaySymbols(lang: lang)

        return VStack(alignment: .leading, spacing: 14) {
            Text(L10n.formatMonthYear(month.firstDayOfMonth, lang: lang))
                .font(BloomTypography.monthTitle)
                .foregroundStyle(BloomColors.textPrimary)

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 4)
                }

                ForEach(Array(month.days.enumerated()), id: \.offset) { _, maybeDate in
                    if let date = maybeDate {
                        BloomDayCellView(
                            date: date,
                            state: store.engine.dayState(
                                for: date,
                                today: store.today,
                                settings: store.settings,
                                records: store.records,
                                highlightOvulation: true
                            ),
                            record: store.record(for: date)
                        )
                        .onTapGesture {
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                            selectedDate = SelectedDateWrapper(date: date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 46)
                    }
                }
            }
        }
    }
}

struct BloomDayCellView: View {
    let date: Date
    let state: CalendarDayVisualState
    let record: DayRecord

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                backgroundRing

                Text(dayNumber)
                    .font(.system(size: 15, weight: textWeight))
                    .foregroundStyle(textColor)
            }
            .frame(width: 36, height: 36)

            // Indicators below date
            HStack(spacing: 3) {
                if record.hasNonPeriodLog && record.intimacy == nil {
                    Circle()
                        .fill(BloomColors.textPrimary)
                        .frame(width: 4, height: 4)
                } else if record.intimacy != nil {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(BloomColors.accentIntimacy)
                    if record.symptoms != nil || !record.notes.isEmpty {
                        Circle()
                            .fill(BloomColors.textPrimary)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var backgroundRing: some View {
        switch state {
        case .loggedPeriod:
            Circle()
                .fill(BloomColors.accentBleed)
        case .predictedPeriod:
            Circle()
                .stroke(
                    BloomColors.accentBleed,
                    style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])
                )
        case .ovulation:
            Circle()
                .stroke(
                    BloomColors.accentInfo,
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 7.0])
                )
        case .predictedFertile:
            Circle()
                .stroke(
                    BloomColors.accentFertile.opacity(0.75),
                    style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])
                )
        case .today:
            Circle()
                .fill(BloomColors.textPrimary)
        case .normal, .future:
            Color.clear
        }
    }

    private var textColor: Color {
        switch state {
        case .loggedPeriod:
            return Color.white
        case .today:
            return BloomColors.ctaForeground
        case .ovulation:
            return BloomColors.accentInfo
        case .future:
            return BloomColors.textTertiary
        case .normal, .predictedPeriod, .predictedFertile:
            return BloomColors.textPrimary
        }
    }

    private var textWeight: Font.Weight {
        switch state {
        case .today, .ovulation: return .semibold
        case .loggedPeriod: return .medium
        default: return .regular
        }
    }
}

struct SelectedDateWrapper: Identifiable {
    let id = UUID()
    let date: Date
}
