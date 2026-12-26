import SwiftUI

struct AboutCycleSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let sources: [(org: String, titleEn: String, titleFr: String, url: String)] = [
        ("NHS", "Periods and fertility in the menstrual cycle", "Règles et fertilité dans le cycle menstruel (NHS)", "https://www.nhs.uk/conditions/periods/fertility-in-the-menstrual-cycle/"),
        ("NHS", "Periods — Overview & normal cycle length", "Règles — Durée normale du cycle (NHS)", "https://www.nhs.uk/conditions/periods/"),
        ("BMJ (2000)", "Wilcox AJ, Dunson D, Baird DD — The timing of the \"fertile window\" in the menstrual cycle", "Wilcox AJ et al. — Fenêtre de fertilité dans le cycle menstruel (BMJ)", "https://www.bmj.com/content/321/7271/1259")
    ]

    var body: some View {
        let lang = store.language

        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                VStack(spacing: 8) {
                    Text(L10n.t("About Your Cycle", fr: "À propos de votre cycle", lang: lang))
                        .font(BloomTypography.modalHeader)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t(
                        "A quick guide to what each phase of your cycle means.",
                        fr: "Un guide simple pour comprendre chaque phase de votre cycle.",
                        lang: lang
                    ))
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)

                // THE PHASES
                VStack(alignment: .leading, spacing: 16) {
                    sectionOverline(L10n.t("THE PHASES", fr: "LES PHASES", lang: lang))

                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(CyclePhase.allCases) { phase in
                            HStack(alignment: .top, spacing: 14) {
                                Image(systemName: phase.systemImage)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(phase.accentColor)
                                    .frame(width: 24, height: 24)
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(phase.localizedDisplayName(lang: lang))
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(BloomColors.textPrimary)

                                    Text(phase.localizedGuideDescription(lang: lang))
                                        .font(BloomTypography.bodySmall)
                                        .foregroundStyle(BloomColors.textSecondary)
                                        .lineSpacing(4)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .bloomCard(cornerRadius: BloomGeometry.cardRadius)
                }

                // HOW PREDICTIONS ARE CALCULATED
                VStack(alignment: .leading, spacing: 12) {
                    sectionOverline(L10n.t("HOW PREDICTIONS ARE CALCULATED", fr: "CALCUL DES PRÉVISIONS", lang: lang))

                    VStack(alignment: .leading, spacing: 12) {
                        Text(L10n.t(
                            "Bloom estimates your upcoming periods using your configured cycle length and period duration, anchored to the start date of your last logged period.",
                            fr: "Bloom estime vos prochaines règles à partir de la date de début de vos dernières règles, de leur durée et de la longueur de votre cycle.",
                            lang: lang
                        ))
                        Text(L10n.t(
                            "For best accuracy, record at least your last 3 cycles (ideally up to 12 months). Bloom automatically adapts to irregular cycles using a recency-weighted average and widens your predicted fertile window when cycle lengths vary.",
                            fr: "Pour une précision optimale, enregistrez au moins vos 3 derniers cycles (voire les 12 derniers mois). Bloom s’adapte automatiquement aux cycles irréguliers par moyenne pondérée et élargit la fenêtre fertile estimée en cas de variation.",
                            lang: lang
                        ))
                        Text(L10n.t(
                            "Your predicted ovulation is estimated around 14 days prior to your next expected period, with the fertile window spanning the days leading up to and just after ovulation.",
                            fr: "L’ovulation est estimée environ 14 jours avant les prochaines règles attendues, entourée d’une fenêtre de fertilité mise en évidence sur le calendrier.",
                            lang: lang
                        ))
                    }
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(4)
                }

                // SOURCES
                VStack(alignment: .leading, spacing: 12) {
                    sectionOverline(L10n.t("SOURCES", fr: "SOURCES", lang: lang))

                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(sources.enumerated()), id: \.offset) { _, source in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "link")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(BloomColors.textSecondary)
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(source.org)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BloomColors.textPrimary)

                                    if let url = URL(string: source.url) {
                                        Link(lang == .fr ? source.titleFr : source.titleEn, destination: url)
                                            .font(BloomTypography.bodySmall)
                                            .foregroundStyle(BloomColors.accentBleed)
                                            .underline()
                                    }
                                }
                            }
                        }
                    }
                }

                Text(L10n.t(
                    "Bloom is intended for personal cycle awareness only and is not a medical device. Predictions should not be used for contraception or medical diagnosis.",
                    fr: "Bloom est destiné au suivi personnel du cycle uniquement et ne constitue pas un dispositif médical. Les prévisions ne doivent pas être utilisées comme moyen de contraception ni de diagnostic.",
                    lang: lang
                ))
                .font(.system(size: 12).italic())
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)
                .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: L10n.t("Close", fr: "Fermer", lang: lang)) {
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
    }

    private func sectionOverline(_ text: String) -> some View {
        Text(text)
            .font(BloomTypography.overline)
            .tracking(1.2)
            .foregroundStyle(BloomColors.textSecondary)
    }
}
