import SwiftUI

struct LogIntimacySheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let targetDate: Date

    @State private var selectedProtection: IntimacyProtection?
    @State private var experiencedPain: Bool = false
    @State private var notes: String = ""

    init(targetDate: Date = Date()) {
        self.targetDate = targetDate
    }

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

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
                }
                .padding(.top, 8)

                Text(L10n.t("Log Intimacy", fr: "Enregistrer l’intimité", lang: lang))
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(IntimacyProtection.allCases) { option in
                        BloomRadioRow(
                            title: option.localizedTitle(lang: lang),
                            isSelected: selectedProtection == option,
                            accentColor: BloomColors.accentIntimacy
                        ) {
                            selectedProtection = option
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(L10n.t("Was it painful? (Optional)", fr: "Était-ce douloureux ? (facultatif)", lang: lang))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomRadioRow(
                        title: L10n.t("Experienced Pain", fr: "Douleur ressentie", lang: lang),
                        isSelected: experiencedPain,
                        accentColor: BloomColors.accentIntimacy
                    ) {
                        experiencedPain.toggle()
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                }
                .padding(.top, 4)

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("Notes (Optional)", fr: "Notes (facultatif)", lang: lang))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomNoteEditor(
                        placeholder: L10n.t("Add any notes...", fr: "Ajouter une note...", lang: lang),
                        text: $notes,
                        height: 100
                    )
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .bloomCanvasBackground()
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: L10n.t("Save", fr: "Enregistrer", lang: lang),
                isDisabled: selectedProtection == nil
            ) {
                guard let protection = selectedProtection else { return }
                store.logIntimacy(
                    on: targetDate,
                    protection: protection,
                    experiencedPain: experiencedPain,
                    notes: notes
                )
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).intimacy {
                selectedProtection = existing.protection
                experiencedPain = existing.experiencedPain
                notes = existing.notes
            }
        }
    }
}
