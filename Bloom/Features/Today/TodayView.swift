import SwiftUI

struct TodayView: View {
    @Environment(CycleStore.self) private var store

    @State private var activeSheet: TodaySheet?

    enum TodaySheet: Identifiable {
        case aboutCycle
        case privacyInfo
        case messages
        case settings
        case logPeriod
        case logIntimacy
        case logSymptoms
        case logNote

        var id: Int { hashValue }
    }

    private let logGridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var lang: AppLanguage { store.language }

    var body: some View {
        let status = store.currentStatus

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerSection

                if status.isPredictionAvailable {
                    currentPhaseCard(status: status)
                    predictionCard(status: status)
                } else {
                    predictionsUnavailableCard
                }

                PersonalInsightCard()

                privacyBanner

                logSection
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .aboutCycle:
                AboutCycleSheet()
            case .privacyInfo:
                PrivacyDetailsSheet()
            case .messages:
                AppMessagesSheet()
            case .settings:
                SettingsView()
            case .logPeriod:
                LogPeriodSheet()
            case .logIntimacy:
                LogIntimacySheet()
            case .logSymptoms:
                LogSymptomsSheet()
            case .logNote:
                LogNoteSheet()
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.t("Today", fr: "Aujourd’hui", lang: lang))
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(L10n.formatToday(store.today, lang: lang))
                    .font(BloomTypography.screenHeader)
                    .foregroundStyle(BloomColors.textPrimary)
            }

            Spacer()

            HStack(spacing: 10) {
                CircularActionButton(
                    systemImage: "envelope",
                    accessibilityLabel: L10n.t("App Messages", fr: "Messages", lang: lang)
                ) {
                    activeSheet = .messages
                }
                CircularActionButton(
                    systemImage: "gearshape",
                    accessibilityLabel: L10n.t("Settings", fr: "Réglages", lang: lang)
                ) {
                    activeSheet = .settings
                }
            }
        }
        .padding(.bottom, 4)
    }

    // MARK: - Current Phase Hero Card

    private func currentPhaseCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                Text(L10n.t("CURRENT PHASE", fr: "PHASE ACTUELLE", lang: lang))
                    .font(BloomTypography.overline)
                    .tracking(1.2)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(status.currentPhase.localizedShortName(lang: lang))
                    .font(BloomTypography.heroPhase)
                    .foregroundStyle(BloomColors.textPrimary)

                Text(L10n.t(
                    "Day \(status.cycleDay) of \(status.cycleLength)",
                    fr: "Jour \(status.cycleDay) sur \(status.cycleLength)",
                    lang: lang
                ))
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)

                if status.isIrregularCycle, let minC = status.minCycleLength, let maxC = status.maxCycleLength {
                    Text(L10n.t(
                        "Adaptive range: \(minC)–\(maxC) days",
                        fr: "Cycle irrégulier · \(minC)–\(maxC) j",
                        lang: lang
                    ))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(BloomColors.accentLuteal)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(BloomColors.accentLuteal.opacity(0.12), in: Capsule())
                    .padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .padding(.horizontal, 16)

            Button {
                activeSheet = .aboutCycle
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(BloomColors.textTertiary)
                    .padding(14)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.t("About your cycle", fr: "À propos de votre cycle", lang: lang))
        }
        .bloomCard(cornerRadius: BloomGeometry.heroRadius)
    }

    // MARK: - Next Period Card

    @ViewBuilder
    private func predictionCard(status: CycleStatusSnapshot) -> some View {
        if store.preferences.trackingGoal == .conception {
            fertileWindowCard(status: status)
        } else {
            nextPeriodCard(status: status)
        }
    }

    private var predictionsUnavailableCard: some View {
        HStack {
            Text(L10n.t("Predictions paused", fr: "Prédictions en pause", lang: lang))
                .font(BloomTypography.bodyLarge)
                .foregroundStyle(BloomColors.textPrimary)
            Spacer()
            InfoButton(content: EvidenceTopic.context.content(lang: lang))
        }
        .padding(18)
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func fertileWindowCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.t("ESTIMATED FERTILE WINDOW", fr: "FENÊTRE FERTILE ESTIMÉE", lang: lang))
                    .font(BloomTypography.overline)
                    .tracking(1.2)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(rangeSentence(status.fertileRange))
                    .font(BloomTypography.bodyLarge)
                    .foregroundStyle(BloomColors.textPrimary)

                Text(status.confidence.localizedTitle(lang: lang))
                    .font(BloomTypography.micro)
                    .foregroundStyle(BloomColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)

            InfoButton(content: EvidenceTopic.conception.content(lang: lang))
        }
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func nextPeriodCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.t("NEXT PERIOD", fr: "PROCHAINES RÈGLES", lang: lang))
                    .font(BloomTypography.overline)
                    .tracking(1.2)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(rangeSentence(status.nextPeriodRange))
                    .font(BloomTypography.bodyLarge)
                    .foregroundStyle(BloomColors.textPrimary)

                Text(status.confidence.localizedTitle(lang: lang))
                    .font(BloomTypography.micro)
                    .foregroundStyle(BloomColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)

            InfoButton(content: EvidenceTopic.prediction.content(lang: lang))
        }
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    // MARK: - Privacy Banner

    private var privacyBanner: some View {
        Button {
            activeSheet = .privacyInfo
        } label: {
            HStack(spacing: 14) {
                PrivacyHexagonIcon(size: 24, color: BloomColors.accentInfo)

                Text(L10n.t(
                    "Your data never leaves this device",
                    fr: "Vos données ne quittent jamais cet appareil",
                    lang: lang
                ))
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textSecondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BloomColors.textTertiary)
            }
            .padding(16)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Log 2x2 Grid

    private var logSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.t("Log", fr: "Enregistrer", lang: lang))
                .font(BloomTypography.sectionTitle)
                .foregroundStyle(BloomColors.textPrimary)
                .padding(.top, 4)

            LazyVGrid(columns: logGridColumns, spacing: 12) {
                logTile(
                    title: L10n.t("Period", fr: "Règles", lang: lang),
                    systemImage: "drop.fill",
                    accent: BloomColors.accentBleed
                ) {
                    activeSheet = .logPeriod
                }

                logTile(
                    title: L10n.t("Intimacy", fr: "Intimité", lang: lang),
                    systemImage: "heart.fill",
                    accent: BloomColors.accentIntimacy
                ) {
                    activeSheet = .logIntimacy
                }

                logTile(
                    title: L10n.t("Symptom", fr: "Symptômes", lang: lang),
                    systemImage: "list.clipboard.fill",
                    accent: BloomColors.accentInfo
                ) {
                    activeSheet = .logSymptoms
                }

                logTile(
                    title: L10n.t("Note", fr: "Note", lang: lang),
                    systemImage: "doc.text.fill",
                    accent: BloomColors.accentNote
                ) {
                    activeSheet = .logNote
                }
            }
        }
    }

    private func logTile(
        title: String,
        systemImage: String,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticManager.impact(.light, enabled: store.settings.hapticsEnabled)
            action()
        } label: {
            VStack(alignment: .leading) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.12))
                        .frame(width: 36, height: 36)

                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(accent)
                }

                Spacer()

                HStack {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .frame(height: 112)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
        .buttonStyle(.plain)
    }

    private func rangeSentence(_ range: BloomDateRange) -> String {
        if store.engine.calendar.isDate(range.start, inSameDayAs: range.end) {
            return L10n.formatDayMonth(range.start, lang: lang)
        }
        let endText = L10n.formatDayMonth(range.end, lang: lang)
        if store.engine.calendar.isDate(range.start, equalTo: range.end, toGranularity: .month) {
            let startDay = L10n.formatDate(range.start, format: "d", lang: lang)
            return "\(startDay)–\(endText)"
        }
        return "\(L10n.formatDayMonth(range.start, lang: lang)) – \(endText)"
    }
}

struct PrivacyDetailsSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language
        VStack(spacing: 20) {
            Spacer()

            PrivacyHexagonIcon(size: 48, color: BloomColors.accentInfo)

            Text(L10n.t("Private by Design", fr: "Confidentiel par conception", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text(L10n.t(
                "Your entries stay encrypted on this device. No account, cloud sync or third-party analytics.",
                fr: "Vos saisies restent chiffrées sur cet appareil. Sans compte, synchronisation cloud ni traceur tiers.",
                lang: lang
            ))
            .font(BloomTypography.bodySmall)
            .foregroundStyle(BloomColors.textSecondary)
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .frame(maxWidth: 310)

            Spacer()

            PrimaryCTAButton(title: L10n.t("Done", fr: "Fermer", lang: lang)) {
                dismiss()
            }
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .padding(.vertical, 20)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}
