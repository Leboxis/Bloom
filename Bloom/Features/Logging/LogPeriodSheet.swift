import SwiftUI

struct LogPeriodSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let targetDate: Date

    @State private var selectedFlow: FlowIntensity?
    @State private var notes: String = ""

    init(targetDate: Date = Date()) {
        self.targetDate = targetDate
    }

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

                Text(L10n.t("Log Period", fr: "Enregistrer les règles", lang: lang))
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                VStack(spacing: 10) {
                    ForEach(FlowIntensity.allCases) { flow in
                        BloomRadioRow(
                            title: flow.localizedTitle(lang: lang),
                            isSelected: selectedFlow == flow,
                            accentColor: BloomColors.accentBleed
                        ) {
                            selectedFlow = flow
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                        } leading: {
                            FlowDropsView(intensity: flow)
                        }
                    }
                }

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
                .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: L10n.t("Save", fr: "Enregistrer", lang: lang),
                isDisabled: selectedFlow == nil
            ) {
                guard let flow = selectedFlow else { return }
                store.logPeriod(on: targetDate, flow: flow, notes: notes)
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).period {
                selectedFlow = existing.flow
                notes = existing.notes
            }
        }
    }
}
