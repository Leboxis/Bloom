import SwiftUI

struct TodayView: View {
    @Environment(CycleStore.self) private var store

    @State private var activeSheet: TodaySheet?
    @State private var selectionFeedbackCount = 0
    @State private var logActionFeedbackCount = 0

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
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    private var lang: AppLanguage { store.language }

    var body: some View {
        let status = store.currentStatus

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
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
            .padding(.top, 14)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .bloomCanvasBackground(accentPhase: status.isPredictionAvailable ? status.currentPhase : nil)
        .animation(AppTheme.Motion.gentleSpring, value: status.currentPhase)
        .animation(AppTheme.Motion.gentleSpring, value: status.cycleDay)
        .sensoryFeedback(.selection, trigger: selectionFeedbackCount) { _, _ in
            store.settings.hapticsEnabled
        }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: logActionFeedbackCount) { _, _ in
            store.settings.hapticsEnabled
        }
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
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.t("Today", fr: "Aujourd’hui", lang: lang))
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(Color.bloomTextSecondary)

                Text(L10n.formatToday(store.today, lang: lang))
                    .font(AppTheme.Typography.screenTitle)
                    .foregroundStyle(Color.bloomTextPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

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
        .padding(.bottom, 2)
    }

    // MARK: - Current Phase Hero Card

    private func currentPhaseCard(status: CycleStatusSnapshot) -> some View {
        let phaseAccent = AppTheme.Gradients.phaseAccent(for: status.currentPhase)
        let phaseInk = AppTheme.Gradients.phaseInk(for: status.currentPhase)

        return ZStack(alignment: .topTrailing) {
            VStack(spacing: 16) {
                Text(L10n.t("CURRENT PHASE", fr: "PHASE ACTUELLE", lang: lang))
                    .font(AppTheme.Typography.overline)
                    .tracking(1.4)
                    .foregroundStyle(Color.bloomTextSecondary)

                CycleProgressRing(
                    cycleDay: status.cycleDay,
                    cycleLength: status.cycleLength,
                    phase: status.currentPhase,
                    lang: lang
                )

                VStack(spacing: 8) {
                    Text(status.currentPhase.localizedShortName(lang: lang))
                        .font(AppTheme.Typography.heroTitle)
                        .foregroundStyle(Color.bloomTextPrimary)
                        .multilineTextAlignment(.center)

                    if status.daysUntilNextPeriod > 0 {
                        Text(L10n.t(
                            "Next period in \(status.daysUntilNextPeriod) days",
                            fr: "Prochaines règles dans \(status.daysUntilNextPeriod) jours",
                            lang: lang
                        ))
                        .font(AppTheme.Typography.bodySmall)
                        .foregroundStyle(Color.bloomTextSecondary)
                        .multilineTextAlignment(.center)
                    }

                    if status.isIrregularCycle {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.system(.caption2, design: .rounded, weight: .semibold))
                                .symbolRenderingMode(.hierarchical)

                            Text(L10n.t(
                                "Adaptive estimate",
                                fr: "Estimation adaptée",
                                lang: lang
                            ))
                            .font(AppTheme.Typography.micro)
                        }
                        .foregroundStyle(phaseInk)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(phaseAccent.opacity(0.18), in: Capsule())
                        .padding(.top, 2)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radii.hero, style: .continuous)
                    .fill(AppTheme.Gradients.phaseSoftGradient(for: status.currentPhase))
            )

            Button {
                selectionFeedbackCount += 1
                activeSheet = .aboutCycle
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color.bloomTextSecondary)
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .padding(6)
            .accessibilityLabel(L10n.t("About your cycle", fr: "À propos de votre cycle", lang: lang))
        }
        .feminineCardStyle(cornerRadius: AppTheme.Radii.hero, useMaterial: true)
    }

    // MARK: - Next Period / Fertile Window Card

    @ViewBuilder
    private func predictionCard(status: CycleStatusSnapshot) -> some View {
        if store.preferences.trackingGoal == .conception {
            fertileWindowCard(status: status)
        } else {
            nextPeriodCard(status: status)
        }
    }

    private var predictionsUnavailableCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.bloomLavender.opacity(0.24))
                    .frame(width: 40, height: 40)

                Image(systemName: "moon.stars.fill")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color.bloomLavenderInk)
            }
            .accessibilityHidden(true)

            Text(L10n.t("Predictions paused", fr: "Prédictions en pause", lang: lang))
                .font(AppTheme.Typography.bodyLarge)
                .foregroundStyle(Color.bloomTextPrimary)

            Spacer()

            InfoButton(content: EvidenceTopic.context.content(lang: lang))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .feminineCardStyle(cornerRadius: AppTheme.Radii.card)
    }

    private func fertileWindowCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.bloomLavender.opacity(0.26))
                        .frame(width: 44, height: 44)

                    Image(systemName: "sparkles")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Color.bloomLavenderInk)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.t("ESTIMATED OVULATION", fr: "OVULATION ESTIMÉE", lang: lang))
                        .font(AppTheme.Typography.overline)
                        .tracking(1.2)
                        .foregroundStyle(Color.bloomTextSecondary)

                    Text(L10n.formatDayMonth(status.estimatedOvulationDate, lang: lang))
                        .font(AppTheme.Typography.sectionTitle)
                        .foregroundStyle(Color.bloomTextPrimary)
                }

                Spacer(minLength: 28)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)

            InfoButton(content: EvidenceTopic.conception.content(lang: lang))
                .padding(4)
        }
        .feminineCardStyle(cornerRadius: AppTheme.Radii.card)
    }

    private func nextPeriodCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.bloomRaspberry.opacity(0.14))
                        .frame(width: 44, height: 44)

                    Image(systemName: "drop.fill")
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Color.bloomRaspberry)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.t("NEXT PERIOD", fr: "PROCHAINES RÈGLES", lang: lang))
                        .font(AppTheme.Typography.overline)
                        .tracking(1.2)
                        .foregroundStyle(Color.bloomTextSecondary)

                    Text(L10n.formatDayMonth(status.nextPeriodStartDate, lang: lang))
                        .font(AppTheme.Typography.sectionTitle)
                        .foregroundStyle(Color.bloomTextPrimary)
                }

                Spacer(minLength: 28)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)

            InfoButton(content: EvidenceTopic.prediction.content(lang: lang))
                .padding(4)
        }
        .feminineCardStyle(cornerRadius: AppTheme.Radii.card)
    }

    // MARK: - Privacy Banner

    private var privacyBanner: some View {
        Button {
            selectionFeedbackCount += 1
            activeSheet = .privacyInfo
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.bloomSage.opacity(0.24))
                        .frame(width: 40, height: 40)

                    PrivacyHexagonIcon(size: 20, color: Color.bloomSageInk)
                }

                Text(L10n.t(
                    "Your data never leaves this device",
                    fr: "Vos données ne quittent jamais cet appareil",
                    lang: lang
                ))
                .font(AppTheme.Typography.bodySmall)
                .foregroundStyle(Color.bloomTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color.bloomTextTertiary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .feminineCardStyle(cornerRadius: AppTheme.Radii.card, useMaterial: true)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Log 2x2 Grid

    private var logSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L10n.t("Log", fr: "Enregistrer", lang: lang))
                .font(AppTheme.Typography.sectionTitle)
                .foregroundStyle(Color.bloomTextPrimary)
                .padding(.top, 4)

            LazyVGrid(columns: logGridColumns, spacing: 14) {
                logTile(
                    title: L10n.t("Period", fr: "Règles", lang: lang),
                    systemImage: "drop.fill",
                    tint: .bloomRaspberry,
                    ink: .bloomRaspberry
                ) {
                    activeSheet = .logPeriod
                }

                logTile(
                    title: L10n.t("Intimacy", fr: "Intimité", lang: lang),
                    systemImage: "heart.fill",
                    tint: .bloomPeach,
                    ink: .bloomPeachInk
                ) {
                    activeSheet = .logIntimacy
                }

                logTile(
                    title: L10n.t("Symptom", fr: "Symptômes", lang: lang),
                    systemImage: "list.clipboard.fill",
                    tint: .bloomLavender,
                    ink: .bloomLavenderInk
                ) {
                    activeSheet = .logSymptoms
                }

                logTile(
                    title: L10n.t("Note", fr: "Note", lang: lang),
                    systemImage: "doc.text.fill",
                    tint: .bloomSage,
                    ink: .bloomSageInk
                ) {
                    activeSheet = .logNote
                }
            }
        }
    }

    private func logTile(
        title: String,
        systemImage: String,
        tint: Color,
        ink: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            logActionFeedbackCount += 1
            withAnimation(AppTheme.Motion.gentleSpring) {
                action()
            }
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.22))
                        .frame(width: 42, height: 42)

                    Image(systemName: systemImage)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(ink)
                }

                HStack(alignment: .center, spacing: 6) {
                    Text(title)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(Color.bloomTextPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 4)

                    Image(systemName: "chevron.right")
                        .font(.system(.caption2, design: .rounded, weight: .bold))
                        .foregroundStyle(Color.bloomTextTertiary)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
            .feminineCardStyle(cornerRadius: AppTheme.Radii.tile)
        }
        .buttonStyle(.plain)
    }
}

struct PrivacyDetailsSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language
        VStack(spacing: 22) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.bloomSage.opacity(0.24))
                    .frame(width: 84, height: 84)

                PrivacyHexagonIcon(size: 44, color: Color.bloomSageInk)
            }

            Text(L10n.t("Private by Design", fr: "Confidentiel par conception", lang: lang))
                .font(AppTheme.Typography.sheetTitle)
                .foregroundStyle(Color.bloomTextPrimary)
                .multilineTextAlignment(.center)

            Text(L10n.t(
                "Your entries stay encrypted on this device. No account, cloud sync or third-party analytics.",
                fr: "Vos saisies restent chiffrées sur cet appareil. Sans compte, synchronisation cloud ni traceur tiers.",
                lang: lang
            ))
            .font(AppTheme.Typography.bodySmall)
            .foregroundStyle(Color.bloomTextSecondary)
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .frame(maxWidth: 310)

            Spacer()

            PrimaryCTAButton(title: L10n.t("Done", fr: "Fermer", lang: lang)) {
                dismiss()
            }
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .padding(.vertical, 24)
        .bloomCanvasBackground()
    }
}
