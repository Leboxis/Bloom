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

                Text("Log Intimacy")
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                VStack(spacing: 10) {
                    ForEach(IntimacyProtection.allCases) { option in
                        BloomRadioRow(
                            title: option.title,
                            isSelected: selectedProtection == option,
                            accentColor: BloomColors.accentIntimacy
                        ) {
                            selectedProtection = option
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Was it painful? (Optional)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomRadioRow(
                        title: "Experienced Pain",
                        isSelected: experiencedPain,
                        accentColor: BloomColors.accentIntimacy
                    ) {
                        experiencedPain.toggle()
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                }
                .padding(.top, 4)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes (Optional)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomNoteEditor(placeholder: "Add any notes...", text: $notes, height: 100)
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: "Save", isDisabled: selectedProtection == nil) {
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
            .background(BloomColors.bgCanvas)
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
