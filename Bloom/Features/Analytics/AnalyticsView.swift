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
                    if snapshot.isIrregularCycle {
                        irregularBanner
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
        .bloomCanvasBackground()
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
                    "Add more periods to refine this date.",
                    fr: "Ajoutez vos règles pour affiner cette date.",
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

    private var irregularBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 16))
                .foregroundStyle(BloomColors.accentLuteal)
                .padding(.top, 1)

            Text(L10n.t(
                "Variable cycle · adaptive estimate",
                fr: "Cycle variable · estimation adaptée",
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

    // MARK: - Horizontal Metric Grid Sections (max 3 per row)

    private var twoColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: 2)
    }

    private var threeColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    }

    private func upcomingSection(snapshot: AnalyticsSnapshot) -> some View {
        gridSection(
            title: L10n.t("Upcoming", fr: "À venir", lang: lang),
            info: EvidenceTopic.prediction.content(lang: lang),
            columns: threeColumns
        ) {
            metricTile(
                label: L10n.t("Next Period", fr: "Prochaines règles", lang: lang),
                value: formattedDate(snapshot.nextPeriodStart),
                valueColor: BloomColors.accentBleed
            )
            metricTile(
                label: L10n.t("Estimated Ovulation", fr: "Ovulation estimée", lang: lang),
                value: formattedDate(snapshot.estimatedOvulationDate),
                valueColor: BloomColors.accentInfo
            )
            metricTile(
                label: L10n.t("Estimated Fertility Start", fr: "Début de fertilité estimé", lang: lang),
                value: formattedDate(snapshot.nextFertileStart),
                valueColor: BloomColors.accentFertile
            )
        }
    }

    private func periodInsightsSection(snapshot: AnalyticsSnapshot) -> some View {
        gridSection(
            title: L10n.t("Period Insights", fr: "Aperçu des règles", lang: lang),
            columns: threeColumns
        ) {
            metricTile(
                label: L10n.t("Most Common Flow", fr: "Flux le plus fréquent", lang: lang),
                value: snapshot.mostCommonFlow?.localizedTitle(lang: lang) ?? "--",
                showDot: true
            )
            metricTile(
                label: L10n.t("Heavy Flow Days", fr: "Jours de flux abondant", lang: lang),
                value: "\(snapshot.heavyFlowDays)"
            )
            metricTile(
                label: L10n.t("Extra Heavy Flow Days", fr: "Jours de flux très abondant", lang: lang),
                value: "\(snapshot.extraHeavyFlowDays)"
            )
        }
    }

    private func historySection(snapshot: AnalyticsSnapshot) -> some View {
        gridSection(
            title: L10n.t("Cycle & Period History", fr: "Historique des cycles", lang: lang),
            columns: twoColumns
        ) {
            Button {
                showingHistorySheet = .cycle
            } label: {
                metricTile(
                    label: L10n.t("Average Cycle", fr: "Cycle moyen", lang: lang),
                    value: L10n.t("\(snapshot.averageCycleLength) days", fr: "\(snapshot.averageCycleLength) jours", lang: lang),
                    showChevron: true
                )
            }
            .buttonStyle(.plain)

            Button {
                showingHistorySheet = .period
            } label: {
                metricTile(
                    label: L10n.t("Average Period", fr: "Durée moyenne des règles", lang: lang),
                    value: L10n.t("\(snapshot.averagePeriodDuration) days", fr: "\(snapshot.averagePeriodDuration) jours", lang: lang),
                    showChevron: true
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func loggingActivitySection(snapshot: AnalyticsSnapshot) -> some View {
        gridSection(
            title: L10n.t("Logging Activity", fr: "Activité de suivi", lang: lang),
            columns: threeColumns
        ) {
            metricTile(
                label: L10n.t("Period Days Logged", fr: "Jours de règles notés", lang: lang),
                value: "\(snapshot.periodDaysLogged)"
            )
            metricTile(
                label: L10n.t("Symptom Logs", fr: "Entrées symptômes", lang: lang),
                value: "\(snapshot.symptomLogsCount)"
            )
            metricTile(
                label: L10n.t("Intimacy Logs", fr: "Entrées intimité", lang: lang),
                value: "\(snapshot.intimacyLogsCount)"
            )
        }
    }

    private func gridSection<Content: View>(
        title: String,
        info: InfoContent? = nil,
        columns: [GridItem],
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

            LazyVGrid(columns: columns, spacing: 10) {
                content()
            }
        }
    }

    private func metricTile(
        label: String,
        value: String,
        valueColor: Color = BloomColors.textPrimary,
        showDot: Bool = false,
        showChevron: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                if showDot {
                    Circle()
                        .fill(BloomColors.accentBleed)
                        .frame(width: 7, height: 7)
                }

                Text(value)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(valueColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                if showChevron {
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
            }

            Text(label)
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func formattedDate(_ date: Date) -> String {
        L10n.formatDayMonth(date, lang: lang)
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
        .bloomCanvasBackground()
    }
}
