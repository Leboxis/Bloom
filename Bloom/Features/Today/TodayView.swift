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

    var body: some View {
        let status = store.currentStatus

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerSection

                currentPhaseCard(status: status)

                nextPeriodCard(status: status)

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
                Text("Today")
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(formattedTodayDate)
                    .font(BloomTypography.screenHeader)
                    .foregroundStyle(BloomColors.textPrimary)
            }

            Spacer()

            HStack(spacing: 10) {
                CircularActionButton(systemImage: "envelope", accessibilityLabel: "App Messages") {
                    activeSheet = .messages
                }
                CircularActionButton(systemImage: "gearshape", accessibilityLabel: "Settings") {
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
                Text("CURRENT PHASE")
                    .font(BloomTypography.overline)
                    .tracking(1.2)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(status.currentPhase.shortName)
                    .font(BloomTypography.heroPhase)
                    .foregroundStyle(BloomColors.textPrimary)

                Text("Day \(status.cycleDay) of \(status.cycleLength)")
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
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
            .accessibilityLabel("About your cycle")
        }
        .BloomCard(cornerRadius: BloomGeometry.heroRadius)
    }

    // MARK: - Next Period Card

    private func nextPeriodCard(status: CycleStatusSnapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 6) {
                Text("NEXT PERIOD")
                    .font(BloomTypography.overline)
                    .tracking(1.2)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(nextPeriodSentence(status: status))
                    .font(BloomTypography.bodyLarge)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)

            Button {
                activeSheet = .aboutCycle
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(BloomColors.textTertiary)
                    .padding(14)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("How predictions are calculated")
        }
        .BloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    // MARK: - Privacy Banner

    private var privacyBanner: some View {
        Button {
            activeSheet = .privacyInfo
        } label: {
            HStack(spacing: 14) {
                PrivacyHexagonIcon(size: 24, color: BloomColors.accentInfo)

                Text("Your data never leaves this device")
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
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Log 2x2 Grid

    private var logSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Log")
                .font(BloomTypography.sectionTitle)
                .foregroundStyle(BloomColors.textPrimary)
                .padding(.top, 4)

            LazyVGrid(columns: logGridColumns, spacing: 12) {
                logTile(
                    title: "Period",
                    systemImage: "drop.fill",
                    accent: BloomColors.accentBleed
                ) {
                    activeSheet = .logPeriod
                }

                logTile(
                    title: "Intimacy",
                    systemImage: "heart.fill",
                    accent: BloomColors.accentIntimacy
                ) {
                    activeSheet = .logIntimacy
                }

                logTile(
                    title: "Symptom",
                    systemImage: "list.clipboard.fill",
                    accent: BloomColors.accentInfo
                ) {
                    activeSheet = .logSymptoms
                }

                logTile(
                    title: "Note",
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
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Formatting

    private var formattedTodayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: store.today)
    }

    private func nextPeriodSentence(status: CycleStatusSnapshot) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM"
        let dateText = formatter.string(from: status.nextPeriodStartDate)
        if status.daysUntilNextPeriod == 0 {
            return "Expected today (\(dateText))"
        } else if status.daysUntilNextPeriod == 1 {
            return "In 1 day starting on \(dateText)"
        } else {
            return "In \(status.daysUntilNextPeriod) days starting on \(dateText)"
        }
    }
}

struct PrivacyDetailsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            PrivacyHexagonIcon(size: 48, color: BloomColors.accentInfo)

            Text("Private by Design")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text("All cycle records, symptoms, intimacy logs, and personal notes are encrypted on-device with iOS file protection. Bloom has no accounts, no cloud sync, and zero third-party analytics.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .frame(maxWidth: 310)

            Spacer()

            PrimaryCTAButton(title: "Done") {
                dismiss()
            }
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .padding(.vertical, 20)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}
