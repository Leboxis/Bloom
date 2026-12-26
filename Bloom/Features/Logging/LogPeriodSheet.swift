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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                        dismiss()
                    }
                    Spacer()
                }
                .padding(.top, 8)

                Text("Log Period")
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                VStack(spacing: 10) {
                    ForEach(FlowIntensity.allCases) { flow in
                        BloomRadioRow(
                            title: flow.title,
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
                    Text("Notes (Optional)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomNoteEditor(placeholder: "Add any notes...", text: $notes, height: 100)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: "Save", isDisabled: selectedFlow == nil) {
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
