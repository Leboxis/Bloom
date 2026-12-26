import SwiftUI

struct LogOvulationSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let targetDate: Date

    @State private var selectedMethod: OvulationMethod = .lhTest
    @State private var notes = ""

    private var lang: AppLanguage { store.language }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    CircularActionButton(
                        systemImage: "xmark",
                        accessibilityLabel: L10n.t("Close", fr: "Fermer", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                    InfoButton(content: EvidenceTopic.prediction.content(lang: lang))
                }
                .padding(.top, 8)

                Text(L10n.t("Ovulation clue", fr: "Indice d’ovulation", lang: lang))
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                Picker(
                    L10n.t("Method", fr: "Méthode", lang: lang),
                    selection: $selectedMethod
                ) {
                    ForEach(OvulationMethod.allCases) { method in
                        Text(method.localizedTitle(lang: lang)).tag(method)
                    }
                }
                .pickerStyle(.menu)
                .tint(BloomColors.accentInfo)
                .padding(16)
                .bloomCard(cornerRadius: BloomGeometry.rowRadius)

                HStack {
                    Image(systemName: "calendar")
                        .foregroundStyle(BloomColors.accentInfo)
                    Text(L10n.formatFullDate(targetDate, lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .bloomCard(cornerRadius: BloomGeometry.rowRadius)

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("Notes (Optional)", fr: "Notes (facultatif)", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomNoteEditor(
                        placeholder: L10n.t("Add any notes...", fr: "Ajouter une note...", lang: lang),
                        text: $notes,
                        height: 96
                    )
                }

                if store.record(for: targetDate).ovulation != nil {
                    Button(role: .destructive) {
                        store.clearOvulation(on: targetDate)
                        dismiss()
                    } label: {
                        Text(L10n.t("Remove clue", fr: "Retirer l’indice", lang: lang))
                            .font(BloomTypography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: L10n.t("Save", fr: "Enregistrer", lang: lang)) {
                store.logOvulation(on: targetDate, method: selectedMethod, notes: notes)
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).ovulation {
                selectedMethod = existing.method
                notes = existing.notes
            }
        }
    }
}
