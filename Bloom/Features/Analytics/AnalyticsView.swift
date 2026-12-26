import SwiftUI

struct AnalyticsView: View {
    @Environment(CycleStore.self) private var store

    @State private var selectedRange: AnalyticsTimeRange = .sixMonths
    @State private var showingHistorySheet: HistoryType?
    @State private var showingPastPeriods = false

    enum HistoryType: Identifiable {
        case cycle
        case period
        var id: Int { hashValue }
    }

    private var lang: AppLanguage { store.language }

    var body: some View {
        let snapshot = store.analytics(for: selectedRange)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerSection

                segmentedRangeControl

                if snapshot.isPredictionAvailable {
                    if snapshot.isIrregularCycle, let minC = snapshot.minCycleLength, let maxC = snapshot.maxCycleLength {
                        irregularBanner(minCycle: minC, maxCycle: maxC)
                    } else if !snapshot.hasEnoughCyclesForPredictions {
                        insufficientDataBanner
                    }

                    averageCycleSection(snapshot: snapshot)
                } else {
                    predictionsUnavailableBanner
                }

                kpiGrid(snapshot: snapshot)

                if snapshot.isPredictionAvailable {
                    upcomingSection(snapshot: snapshot)
                }

                periodInsightsSection(snapshot: snapshot)

                PersonalInsightCard()

                historySection(snapshot: snapshot)

                loggingActivitySection(snapshot: snapshot)

                Text(L10n.t(
                    "Analytics improve as you log more data.",
                    fr: "Les analyses s’affinent au fil de vos enregistrements.",
                    lang: lang
                ))
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 6)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .sheet(item: $showingHistorySheet) { type in
            CycleHistoryDetailSheet(type: type, snapshot: snapshot)
        }
        .sheet(isPresented: $showingPastPeriods) {
            PastPeriodsSheet()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(L10n.t("Personal cycle insights", fr: "Aperçu personnel de votre cycle", lang: lang))
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)

            Text(L10n.t("My Analytics", fr: "Mes Analyses", lang: lang))
                .font(BloomTypography.analyticsTitle)
                .foregroundStyle(BloomColors.textPrimary)
        }
    }

    // MARK: - Custom Segmented Control

    private var segmentedRangeControl: some View {
        HStack(spacing: 4) {
            ForEach(AnalyticsTimeRange.allCases) { range in
                let isSelected = selectedRange == range
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedRange = range
                    }
                    HapticManager.selection(enabled: store.settings.hapticsEnabled)
                } label: {
                    Text(range.localizedTitle(lang: lang))
                        .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? BloomColors.textPrimary : BloomColors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            isSelected ? BloomColors.bgCard : Color.clear,
                            in: Capsule()
                        )
                        .shadow(
                            color: isSelected ? Color.black.opacity(0.06) : .clear,
                            radius: 4,
                            x: 0,
                            y: 2
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(BloomColors.bgCardSecondary, in: Capsule())
    }

    // MARK: - Banners

    private var predictionsUnavailableBanner: some View {
        HStack {
            Text(L10n.t("Predictions paused for this context", fr: "Prédictions en pause pour ce contexte", lang: lang))
                .font(BloomTypography.caption)
                .foregroundStyle(BloomColors.textSecondary)
            Spacer()
            InfoButton(content: EvidenceTopic.context.content(lang: lang))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .bloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCardSecondary, showBorder: false)
    }

    private var insufficientDataBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle")
                    .font(.system(size: 16))
                    .foregroundStyle(BloomColors.textSecondary)
                    .padding(.top, 1)

                Text(L10n.t(
                    "Add 3 cycles to personalize estimates.",
                    fr: "Ajoutez 3 cycles pour affiner les estimations.",
                    lang: lang
                ))
                .font(BloomTypography.caption)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)
            }

            Button {
                showingPastPeriods = true
            } label: {
                Text(L10n.t("+ Add past periods", fr: "+ Saisir des règles passées", lang: lang))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BloomColors.accentBleed)
                    .padding(.leading, 26)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .bloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCardSecondary, showBorder: false)
    }

    private func irregularBanner(minCycle: Int, maxCycle: Int) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 16))
                .foregroundStyle(BloomColors.accentLuteal)
                .padding(.top, 1)

            Text(L10n.t(
                "\(minCycle)–\(maxCycle) days · wider ranges",
                fr: "\(minCycle)–\(maxCycle) j · fourchettes élargies",
                lang: lang
            ))
            .font(BloomTypography.caption)
            .foregroundStyle(BloomColors.textSecondary)
            .lineSpacing(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .bloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.accentLuteal.opacity(0.10), showBorder: false)
    }

    // MARK: - Average Cycle Donut Card

    private func averageCycleSection(snapshot: AnalyticsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L10n.t("Average Cycle", fr: "Cycle moyen", lang: lang))
                    .font(BloomTypography.sectionTitle)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                InfoButton(content: EvidenceTopic.luteal.content(lang: lang))
            }

            CycleDonutView(
                bleedDays: snapshot.averagePeriodDuration,
                follicularDays: snapshot.follicularDuration,
                lutealDays: snapshot.lutealDuration,
                lutealRange: snapshot.lutealRange,
                lang: lang
            )
            .padding(24)
            .frame(maxWidth: .infinity)
            .bloomCard(cornerRadius: BloomGeometry.analyticsCardRadius)
        }
    }

    // MARK: - 2-Column KPI Grid

    private func kpiGrid(snapshot: AnalyticsSnapshot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                IconBadgeView(systemImage: "chart.bar.fill", color: BloomColors.accentFertile)

                VStack(alignment: .leading, spacing: 2) {
                    Text(snapshot.cyclesTracked.map(String.init) ?? "--")
                        .font(BloomTypography.kpiLarge)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t("Cycles Tracked", fr: "Cycles suivis", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)

            VStack(alignment: .leading, spacing: 12) {
                IconBadgeView(systemImage: "calendar", color: BloomColors.accentLuteal)

                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.formatShortMonthYear(snapshot.trackingSince, lang: lang))
                        .font(BloomTypography.kpiMedium)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t("Tracking Since", fr: "Suivi depuis", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
    }

    // MARK: - Grouped List Sections

    private func upcomingSection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(
            title: L10n.t("Upcoming", fr: "À venir", lang: lang),
            info: EvidenceTopic.prediction.content(lang: lang)
        ) {
            HStack {
                Text(L10n.t("Next Period", fr: "Prochaines règles", lang: lang))
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formattedRange(start: snapshot.nextPeriodRange.start, end: snapshot.nextPeriodRange.end))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.accentBleed)
                    Text(snapshot.confidence.localizedTitle(lang: lang))
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            HStack {
                Text(L10n.t("Estimated Ovulation", fr: "Ovulation estimée", lang: lang))
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                Text(formattedRange(start: snapshot.ovulationRange.start, end: snapshot.ovulationRange.end))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BloomColors.accentInfo)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            HStack {
                Text(L10n.t("Next Fertile Window", fr: "Fenêtre de fertilité", lang: lang))
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formattedRange(start: snapshot.fertileRange.start, end: snapshot.fertileRange.end))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.accentFertile)
                    Text(snapshot.confidence.localizedTitle(lang: lang))
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }

    private func periodInsightsSection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: L10n.t("Period Insights", fr: "Aperçu des règles", lang: lang)) {
            HStack {
                Text(L10n.t("Most Common Flow", fr: "Flux le plus fréquent", lang: lang))
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(BloomColors.accentBleed)
                        .frame(width: 8, height: 8)
                    Text(snapshot.mostCommonFlow?.localizedTitle(lang: lang) ?? "--")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.textPrimary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            metricRow(label: L10n.t("Heavy Flow Days", fr: "Jours de flux abondant", lang: lang), value: "\(snapshot.heavyFlowDays)")

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            metricRow(label: L10n.t("Extra Heavy Flow Days", fr: "Jours de flux très abondant", lang: lang), value: "\(snapshot.extraHeavyFlowDays)")
        }
    }

    private func historySection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: L10n.t("Cycle & Period History", fr: "Historique des cycles", lang: lang)) {
            Button {
                showingHistorySheet = .cycle
            } label: {
                HStack {
                    Text(L10n.t("Average Cycle", fr: "Cycle moyen", lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                    Spacer()
                    Text(L10n.t("\(snapshot.averageCycleLength) days", fr: "\(snapshot.averageCycleLength) jours", lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            Button {
                showingHistorySheet = .period
            } label: {
                HStack {
                    Text(L10n.t("Average Period", fr: "Durée moyenne des règles", lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                    Spacer()
                    Text(L10n.t("\(snapshot.averagePeriodDuration) days", fr: "\(snapshot.averagePeriodDuration) jours", lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
        }
    }

    private func loggingActivitySection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: L10n.t("Logging Activity", fr: "Activité de suivi", lang: lang)) {
            metricRow(label: L10n.t("Period Days Logged", fr: "Jours de règles notés", lang: lang), value: "\(snapshot.periodDaysLogged)")
            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)
            metricRow(label: L10n.t("Symptom Logs", fr: "Entrées symptômes", lang: lang), value: "\(snapshot.symptomLogsCount)")
            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)
            metricRow(label: L10n.t("Intimacy Logs", fr: "Entrées intimité", lang: lang), value: "\(snapshot.intimacyLogsCount)")
        }
    }

    private func groupedSection<Content: View>(
        title: String,
        info: InfoContent? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(BloomTypography.sectionTitle)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                if let info {
                    InfoButton(content: info)
                }
            }

            VStack(spacing: 0) {
                content()
            }
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
    }

    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(BloomColors.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func formattedRange(start: Date, end: Date) -> String {
        let dayText = L10n.formatDate(start, format: "d", lang: lang)
        let endText = L10n.formatDate(end, format: "d MMM", lang: lang)
        let sameMonth = store.engine.calendar.isDate(start, equalTo: end, toGranularity: .month)
        if sameMonth {
            return "\(dayText)–\(endText)"
        } else {
            let startText = L10n.formatDate(start, format: "d MMM", lang: lang)
            return "\(startText)–\(endText)"
        }
    }
}

struct CycleHistoryDetailSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let type: AnalyticsView.HistoryType
    let snapshot: AnalyticsSnapshot

    var body: some View {
        let lang = store.language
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

            Text(type == .cycle
                 ? L10n.t("Cycle History", fr: "Historique des cycles", lang: lang)
                 : L10n.t("Period History", fr: "Historique des règles", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text(type == .cycle
                     ? L10n.t("Current Average", fr: "Moyenne actuelle", lang: lang)
                     : L10n.t("Current Period Average", fr: "Durée moyenne des règles", lang: lang))
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
                Text(type == .cycle
                     ? L10n.t("\(snapshot.averageCycleLength) days", fr: "\(snapshot.averageCycleLength) jours", lang: lang)
                     : L10n.t("\(snapshot.averagePeriodDuration) days", fr: "\(snapshot.averagePeriodDuration) jours", lang: lang))
                    .font(BloomTypography.kpiLarge)
                    .foregroundStyle(BloomColors.textPrimary)

                if type == .cycle, let minC = snapshot.minCycleLength, let maxC = snapshot.maxCycleLength {
                    Text(L10n.t("Observed range: \(minC)–\(maxC) days", fr: "Amplitude observée : \(minC)–\(maxC) jours", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)

            Text(L10n.t(
                "More entries refine these estimates.",
                fr: "Plus de saisies affinent ces estimations.",
                lang: lang
            ))
            .font(BloomTypography.bodySmall)
            .foregroundStyle(BloomColors.textSecondary)
            .lineSpacing(4)

            Spacer()

            PrimaryCTAButton(title: L10n.t("Done", fr: "Fermer", lang: lang)) {
                dismiss()
            }
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .padding(.bottom, 16)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}
