import SwiftUI

struct LogNoteSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let targetDate: Date

    @State private var noteText: String = ""
    @FocusState private var isFocused: Bool

    init(targetDate: Date = Date()) {
        self.targetDate = targetDate
    }

    private var lang: AppLanguage { store.language }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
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

            Text(L10n.t("Log Note", fr: "Ajouter une note", lang: lang))
                .font(BloomTypography.sheetTitle)
                .foregroundStyle(BloomColors.textPrimary)

            Text(L10n.t(
                "Write a note about how you're feeling or anything you want to remember.",
                fr: "Notez comment vous vous sentez ou tout ce que vous souhaitez retenir.",
                lang: lang
            ))
            .font(BloomTypography.bodySmall)
            .foregroundStyle(BloomColors.textSecondary)
            .lineSpacing(3)

            Spacer(minLength: 24)

            BloomNoteEditor(
                placeholder: L10n.t("Write your note...", fr: "Écrivez votre note...", lang: lang),
                text: $noteText,
                height: 110
            )
            .focused($isFocused)

            PrimaryCTAButton(
                title: L10n.t("Log Note", fr: "Enregistrer la note", lang: lang),
                isDisabled: noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ) {
                store.logNote(on: targetDate, text: noteText)
                dismiss()
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .onAppear {
            isFocused = true
        }
    }
}
