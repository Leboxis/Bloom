import SwiftUI
import UIKit

struct AppMessagesSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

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

            Text(L10n.t("App Messages", fr: "Messages", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.t("Welcome to Bloom", fr: "Bienvenue sur Bloom", lang: lang))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(BloomColors.textPrimary)

                Text(L10n.t(
                    "Your cycle data is stored exclusively on this device. No cloud servers, no tracking, no accounts.",
                    fr: "Vos données de cycle sont stockées exclusivement sur cet appareil. Aucun serveur cloud, aucun traceur, aucun compte requis.",
                    lang: lang
                ))
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)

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

struct CalendarStylePickerView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(L10n.t(
                    "Choose how the Calendar tab renders your cycle, fertile window, ovulation, and logged days.",
                    fr: "Choisissez le style d’affichage du calendrier pour vos règles, votre fenêtre fertile et l’ovulation.",
                    lang: lang
                ))
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .padding(.top, 4)

                ForEach(CalendarVisualStyle.allCases) { style in
                    let isSelected = store.settings.calendarStyle == style
                    Button {
                        store.settings.calendarStyle = style
                        store.save()
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    } label: {
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(style.localizedTitle(lang: lang))
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(BloomColors.textPrimary)
                                Text(style.localizedSubtitle(lang: lang))
                                    .font(BloomTypography.caption)
                                    .foregroundStyle(BloomColors.textSecondary)
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .stroke(isSelected ? BloomColors.accentBleed : BloomColors.borderSubtle, lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                                if isSelected {
                                    Circle()
                                        .fill(BloomColors.accentBleed)
                                        .frame(width: 12, height: 12)
                                }
                            }
                        }
                        .padding(16)
                        .bloomCard(cornerRadius: BloomGeometry.ctaRadius)
                    }
                    .buttonStyle(.plain)
                }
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
                Text(L10n.t("Calendar Style", fr: "Style du calendrier", lang: lang))
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
    }
}

struct ExportBackupSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var copied = false

    var body: some View {
        let lang = store.language
        let json = store.exportJSONString()

        VStack(alignment: .leading, spacing: 16) {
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

            Text(L10n.t("Export My Data", fr: "Exporter mes données", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text(L10n.t(
                "Your complete on-device backup in portable JSON format.",
                fr: "Votre sauvegarde locale complète au format JSON portable.",
                lang: lang
            ))
            .font(BloomTypography.bodySmall)
            .foregroundStyle(BloomColors.textSecondary)

            ScrollView {
                Text(json)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(BloomColors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
            }
            .bloomCard(cornerRadius: BloomGeometry.rowRadius)

            HStack(spacing: 12) {
                ShareLink(item: json) {
                    Text(L10n.t("Share Backup", fr: "Partager", lang: lang))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(BloomColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: BloomGeometry.ctaHeight)
                        .bloomCard(cornerRadius: BloomGeometry.ctaRadius)
                }

                PrimaryCTAButton(
                    title: copied
                        ? L10n.t("Copied", fr: "Copié", lang: lang)
                        : L10n.t("Copy JSON", fr: "Copier JSON", lang: lang)
                ) {
                    UIPasteboard.general.string = json
                    copied = true
                    HapticManager.notification(.success, enabled: store.settings.hapticsEnabled)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}

struct DoctorsReportSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language
        let snapshot = store.analytics(for: .twelveMonths)
        let summaryText = lang.isFrench ? """
        Bloom — Résumé personnel du cycle (12 mois)
        Durée moyenne du cycle : \(snapshot.averageCycleLength) jours
        Durée moyenne des règles : \(snapshot.averagePeriodDuration) jours
        Régularité : \(snapshot.isIrregularCycle ? "Cycles irréguliers détectés" : "Cycles réguliers")
        Jours de règles notés : \(snapshot.periodDaysLogged)
        Jours de flux abondant : \(snapshot.heavyFlowDays)
        Jours de flux très abondant : \(snapshot.extraHeavyFlowDays)
        Entrées de symptômes : \(snapshot.symptomLogsCount)
        """ : """
        Bloom — Personal Cycle Summary (12 months)
        Average Cycle Length: \(snapshot.averageCycleLength) days
        Average Period Duration: \(snapshot.averagePeriodDuration) days
        Regularity: \(snapshot.isIrregularCycle ? "Irregular cycles detected" : "Regular cycles")
        Period Days Logged: \(snapshot.periodDaysLogged)
        Heavy Flow Days: \(snapshot.heavyFlowDays)
        Extra Heavy Flow Days: \(snapshot.extraHeavyFlowDays)
        Symptom Logs: \(snapshot.symptomLogsCount)
        """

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

            Text(L10n.t("Doctor's Report", fr: "Rapport médical", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text(summaryText)
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textPrimary)
                .lineSpacing(5)
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .bloomCard(cornerRadius: BloomGeometry.cardRadius)

            Spacer()

            ShareLink(item: summaryText) {
                Text(L10n.t("Share Report", fr: "Partager le rapport", lang: lang))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(BloomColors.ctaForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: BloomGeometry.ctaHeight)
                    .background(
                        BloomColors.textPrimary,
                        in: RoundedRectangle(cornerRadius: BloomGeometry.ctaRadius, style: .continuous)
                    )
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}

struct AboutBloomView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language
        VStack(spacing: 16) {
            Spacer()

            BloomLogoBadge(size: 72)

            Text("Bloom")
                .font(BloomTypography.sheetTitle)
                .foregroundStyle(BloomColors.textPrimary)

            Text(L10n.t("Version 1.0 · 100% On-Device", fr: "Version 1.0 · 100 % sur l’appareil", lang: lang))
                .font(BloomTypography.caption)
                .foregroundStyle(BloomColors.textSecondary)

            Text(L10n.t(
                "Private, calm, and transparent cycle tracking built with zero cloud dependencies.",
                fr: "Un suivi de cycle confidentiel, apaisant et transparent, sans aucun serveur cloud.",
                lang: lang
            ))
            .font(BloomTypography.bodySmall)
            .foregroundStyle(BloomColors.textSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)

            Spacer()
        }
        .frame(maxWidth: .infinity)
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
                Text(L10n.t("About Bloom", fr: "À propos de Bloom", lang: lang))
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
    }
}
