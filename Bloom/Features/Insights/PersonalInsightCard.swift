import SwiftUI

struct PersonalInsightCard: View {
    @Environment(CycleStore.self) private var store

    private var lang: AppLanguage { store.language }

    var body: some View {
        if let insight = store.symptomInsight {
            content(insight: insight)
        } else if store.preferences.prospectiveSymptomTrackingEnabled {
            emptyProspectiveCard
        }
    }

    private var emptyProspectiveCard: some View {
        HStack {
            Text(L10n.t("No trend yet", fr: "Pas encore de tendance", lang: lang))
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textSecondary)
            Spacer()
            InfoButton(content: EvidenceTopic.pmdd.content(lang: lang))
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func content(insight: SymptomInsight) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(store.preferences.prospectiveSymptomTrackingEnabled
                    ? L10n.t("Prospective tracking", fr: "Suivi prospectif", lang: lang)
                    : L10n.t("Your trend", fr: "Votre tendance", lang: lang))
                    .font(BloomTypography.sectionTitle)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                InfoButton(content: store.preferences.prospectiveSymptomTrackingEnabled
                    ? EvidenceTopic.pmdd.content(lang: lang)
                    : EvidenceTopic.symptoms.content(lang: lang))
            }

            Text("\(insight.symptom.localizedTitle(lang: lang)) · \(insight.phase.localizedShortName(lang: lang)) · \(insight.count)×")
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textSecondary)

            if store.preferences.wellnessSuggestionsEnabled,
               let suggestion = wellnessSuggestion(for: insight.symptom) {
                Text(suggestion)
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.accentFertile)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func wellnessSuggestion(for symptom: SymptomType) -> String? {
        switch symptom {
        case .cramps, .lowerBackPain, .stomachAche:
            return L10n.t("Gentle movement if you feel like it.", fr: "Mouvement doux si vous le souhaitez.", lang: lang)
        case .lowEnergy, .exhausted, .afternoonSlump, .insomnia, .disruptedSleep:
            return L10n.t("Rest if possible.", fr: "Repos si possible.", lang: lang)
        case .anxious, .stressed, .feelingLow, .irritable:
            return L10n.t("Take a break that works for you.", fr: "Une pause qui vous fait du bien.", lang: lang)
        default:
            return nil
        }
    }
}
