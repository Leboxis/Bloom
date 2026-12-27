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

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var lang: AppLanguage { store.language }

    private var hasExistingPeriod: Bool {
        store.record(for: targetDate).period != nil
    }

    var body: some View {
        let isRemoving = hasExistingPeriod && selectedFlow == nil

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

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(FlowIntensity.allCases) { flow in
                        BloomRadioRow(
                            title: flow.localizedTitle(lang: lang),
                            isSelected: selectedFlow == flow,
                            accentColor: BloomColors.accentBleed
                        ) {
                            selectedFlow = (selectedFlow == flow) ? nil : flow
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
        .bloomCanvasBackground()
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: isRemoving
                    ? L10n.t("Remove Period", fr: "Annuler les règles", lang: lang)
                    : L10n.t("Save", fr: "Enregistrer", lang: lang),
                isDisabled: selectedFlow == nil && !hasExistingPeriod
            ) {
                if let flow = selectedFlow {
                    store.logPeriod(on: targetDate, flow: flow, notes: notes)
                } else if hasExistingPeriod {
                    store.clearPeriod(on: targetDate)
                    HapticManager.notification(.success, enabled: store.settings.hapticsEnabled)
                }
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).period {
                selectedFlow = existing.flow
                notes = existing.notes
            }
        }
    }
}
