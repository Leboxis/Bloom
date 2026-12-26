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

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                Spacer()
            }
            .padding(.top, 8)

            Text("Log Note")
                .font(BloomTypography.sheetTitle)
                .foregroundStyle(BloomColors.textPrimary)

            Text("Write a note about how you're feeling or anything you want to remember.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)

            Spacer(minLength: 24)

            BloomNoteEditor(placeholder: "Write your note...", text: $noteText, height: 110)
                .focused($isFocused)

            PrimaryCTAButton(
                title: "Log Note",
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
