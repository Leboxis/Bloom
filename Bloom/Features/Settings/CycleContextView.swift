import SwiftUI

struct CycleContextView: View {
    @Environment(CycleStore.self) private var store

    private var lang: AppLanguage { store.language }

    var body: some View {
        @Bindable var bindableStore = store

        ScrollView {
            VStack(spacing: 16) {
                pickerCard(
                    title: L10n.t("Cycle context", fr: "Contexte du cycle", lang: lang),
                    selection: $bindableStore.preferences.hormoneContext,
                    options: HormoneContext.allCases,
                    titleFor: { $0.localizedTitle(lang: lang) },
                    info: EvidenceTopic.context.content(lang: lang)
                )

                pickerCard(
                    title: L10n.t("Main goal", fr: "Objectif principal", lang: lang),
                    selection: $bindableStore.preferences.trackingGoal,
                    options: TrackingGoal.allCases,
                    titleFor: { $0.localizedTitle(lang: lang) },
                    info: EvidenceTopic.conception.content(lang: lang)
                )

                VStack(spacing: 0) {
                    toggleRow(
                        title: L10n.t("Inclusive French", fr: "Français inclusif", lang: lang),
                        isOn: $bindableStore.preferences.neutralLanguageEnabled
                    )
                    Divider().overlay(BloomColors.borderSubtle)
                    toggleRow(
                        title: L10n.t("Wellness suggestions", fr: "Suggestions bien-être", lang: lang),
                        isOn: $bindableStore.preferences.wellnessSuggestionsEnabled,
                        info: EvidenceTopic.wellbeing.content(lang: lang)
                    )
                    Divider().overlay(BloomColors.borderSubtle)
                    toggleRow(
                        title: L10n.t("Prospective tracking · 2 cycles", fr: "Suivi prospectif · 2 cycles", lang: lang),
                        isOn: Binding(
                            get: { store.preferences.prospectiveSymptomTrackingEnabled },
                            set: { isOn in
                                store.preferences.prospectiveSymptomTrackingEnabled = isOn
                                store.preferences.prospectiveSymptomTrackingStartDate = isOn ? store.today : nil
                            }
                        ),
                        info: EvidenceTopic.pmdd.content(lang: lang)
                    )
                }
                .padding(.horizontal, 16)
                .bloomCard(cornerRadius: BloomGeometry.cardRadius)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 20)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationTitle(L10n.t("Context & goals", fr: "Contexte & objectifs", lang: lang))
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: store.preferences) {
            store.save()
        }
    }

    private func pickerCard<Selection: Hashable>(
        title: String,
        selection: Binding<Selection>,
        options: [Selection],
        titleFor: @escaping (Selection) -> String,
        info: InfoContent
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
                Spacer()
                InfoButton(content: info)
            }

            Picker(title, selection: selection) {
                ForEach(options, id: \.self) { option in
                    Text(titleFor(option)).tag(option)
                }
            }
            .pickerStyle(.menu)
            .tint(BloomColors.accentBleed)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .bloomCard(cornerRadius: BloomGeometry.cardRadius)
    }

    private func toggleRow(
        title: String,
        isOn: Binding<Bool>,
        info: InfoContent? = nil
    ) -> some View {
        HStack {
            Text(title)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)
            Spacer()
            if let info {
                InfoButton(content: info)
            }
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(BloomColors.accentBleed)
        }
        .frame(minHeight: 52)
    }
}
