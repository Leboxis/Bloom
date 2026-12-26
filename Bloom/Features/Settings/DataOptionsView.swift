import SwiftUI

struct DataOptionsView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var lastPeriodDate: Date = Date()
    @State private var periodDuration: Int = 6
    @State private var cycleLength: Int = 30
    @State private var showDatePicker: Bool = false
    @State private var showingPastPeriods: Bool = false

    private var lang: AppLanguage { store.language }

    private var hasChanges: Bool {
        !store.engine.calendar.isDate(lastPeriodDate, inSameDayAs: store.settings.lastPeriodStartDate)
            || periodDuration != store.settings.periodDuration
            || cycleLength != store.settings.cycleLength
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(L10n.t(
                    "Adjust your baseline cycle values. These are used for predictions until enough complete cycles have been logged.",
                    fr: "Ajustez vos valeurs de cycle de référence. Elles servent de base tant que vous n’avez pas enregistré au moins 3 cycles complets.",
                    lang: lang
                ))
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)
                .padding(.top, 4)

                // Card 1: Last Period Start Date
                VStack(spacing: 12) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showDatePicker.toggle()
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L10n.t("Last Period Start Date", fr: "Date des dernières règles", lang: lang))
                                    .font(BloomTypography.caption)
                                    .foregroundStyle(BloomColors.textSecondary)

                                Text(L10n.formatDate(lastPeriodDate, format: "d MMMM yyyy", lang: lang))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(BloomColors.textPrimary)
                            }
                            Spacer()
                            Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(BloomColors.textTertiary)
                        }
                    }
                    .buttonStyle(.plain)

                    if showDatePicker {
                        Divider().overlay(BloomColors.borderSubtle)
                        DatePicker(
                            L10n.t("Last Period Start Date", fr: "Date des dernières règles", lang: lang),
                            selection: $lastPeriodDate,
                            in: ...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .tint(BloomColors.accentBleed)
                        .environment(\.locale, lang.locale)
                    }
                }
                .padding(16)
                .bleedCard(cornerRadius: BloomGeometry.ctaRadius)

                // Card 2: Period Duration
                stepperCard(
                    title: L10n.t("Period Duration", fr: "Durée des règles", lang: lang),
                    valueText: L10n.t("\(periodDuration) days", fr: "\(periodDuration) jours", lang: lang),
                    canDecrement: periodDuration > 2,
                    canIncrement: periodDuration < 14,
                    onDecrement: {
                        periodDuration -= 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    },
                    onIncrement: {
                        periodDuration += 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                )

                // Card 3: Cycle Length
                stepperCard(
                    title: L10n.t("Cycle Length", fr: "Durée du cycle", lang: lang),
                    valueText: L10n.t("\(cycleLength) days", fr: "\(cycleLength) jours", lang: lang),
                    canDecrement: cycleLength > 21,
                    canIncrement: cycleLength < 45,
                    onDecrement: {
                        cycleLength -= 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    },
                    onIncrement: {
                        cycleLength += 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                )

                // Quick add past periods (3-12 months)
                Button {
                    showingPastPeriods = true
                } label: {
                    HStack(spacing: 12) {
                        IconBadgeView(systemImage: "calendar.badge.plus", color: BloomColors.accentBleed)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.t("Record Past Cycles (3–12 months)", fr: "Saisir des cycles passés (3–12 mois)", lang: lang))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(BloomColors.textPrimary)
                            Text(L10n.t("Improves accuracy for regular & irregular cycles", fr: "Affine les prévisions, même pour cycles irréguliers", lang: lang))
                                .font(BloomTypography.micro)
                                .foregroundStyle(BloomColors.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(BloomColors.textTertiary)
                    }
                    .padding(14)
                    .bleedCard(cornerRadius: BloomGeometry.ctaRadius)
                }
                .buttonStyle(.plain)

                // Info Card
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.t("About These Values", fr: "À propos de ces valeurs", lang: lang))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t(
                        "After you log 3 complete cycles (ideally up to 12 months), Bloom automatically computes adaptive averages from your history and adjusts for irregular cycles.",
                        fr: "Dès 3 cycles complets enregistrés (idéalement jusqu’à 12 mois), Bloom calcule automatiquement vos moyennes adaptatives et s’ajuste aux cycles irréguliers.",
                        lang: lang
                    ))
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(3)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .bleedCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCardSecondary, showBorder: false)
                .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .top) {
            ZStack {
                HStack {
                    CircularActionButton(
                        systemImage: "chevron.left",
                        accessibilityLabel: L10n.t("Back", fr: "Retour", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                }
                Text(L10n.t("Data Options", fr: "Options de cycle", lang: lang))
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: L10n.t("Save Changes", fr: "Enregistrer", lang: lang),
                isDisabled: !hasChanges
            ) {
                store.updateCycleOptions(
                    lastPeriodStart: lastPeriodDate,
                    periodDuration: periodDuration,
                    cycleLength: cycleLength
                )
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
        .sheet(isPresented: $showingPastPeriods) {
            PastPeriodsSheet()
        }
        .onAppear {
            lastPeriodDate = store.settings.lastPeriodStartDate
            periodDuration = store.settings.periodDuration
            cycleLength = store.settings.cycleLength
        }
    }

    private func stepperCard(
        title: String,
        valueText: String,
        canDecrement: Bool,
        canIncrement: Bool,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(valueText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(BloomColors.textPrimary)
            }

            Spacer()

            HStack(spacing: 0) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(canDecrement ? BloomColors.textPrimary : BloomColors.textTertiary)
                        .frame(width: 37, height: 34)
                }
                .buttonStyle(.plain)
                .disabled(!canDecrement)
                .accessibilityLabel("Decrease \(title)")

                Rectangle()
                    .fill(BloomColors.borderSubtle)
                    .frame(width: 1, height: 18)

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(canIncrement ? BloomColors.textPrimary : BloomColors.textTertiary)
                        .frame(width: 37, height: 34)
                }
                .buttonStyle(.plain)
                .disabled(!canIncrement)
                .accessibilityLabel("Increase \(title)")
            }
            .frame(width: 76, height: 34)
            .background(BloomColors.bgCardSecondary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(16)
        .bleedCard(cornerRadius: BloomGeometry.ctaRadius)
    }
}
