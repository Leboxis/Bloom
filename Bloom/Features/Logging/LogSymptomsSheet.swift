import SwiftUI

struct LogSymptomsSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let targetDate: Date

    @State private var selectedSymptoms: Set<SymptomType> = []
    @State private var notes: String = ""

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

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

                Text("Log Symptom(s)")
                    .font(BloomTypography.sheetTitle)
                    .foregroundStyle(BloomColors.textPrimary)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(SymptomType.allCases) { symptom in
                        let isSelected = selectedSymptoms.contains(symptom)
                        Button {
                            if isSelected {
                                selectedSymptoms.remove(symptom)
                            } else {
                                selectedSymptoms.insert(symptom)
                            }
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                        } label: {
                            Text(symptom.rawValue)
                                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                                .foregroundStyle(isSelected ? BloomColors.accentInfo : BloomColors.textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.85)
                                .padding(.horizontal, 10)
                                .frame(maxWidth: .infinity)
                                .frame(height: BloomGeometry.symptomChipHeight)
                                .background(
                                    isSelected ? BloomColors.accentInfo.opacity(0.14) : BloomColors.bgCard,
                                    in: RoundedRectangle(cornerRadius: BloomGeometry.chipRadius, style: .continuous)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: BloomGeometry.chipRadius, style: .continuous)
                                        .stroke(
                                            isSelected ? BloomColors.accentInfo : BloomColors.borderSubtle,
                                            lineWidth: isSelected ? 1.4 : 1
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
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
            PrimaryCTAButton(title: "Save", isDisabled: selectedSymptoms.isEmpty) {
                let ordered = SymptomType.allCases.filter { selectedSymptoms.contains($0) }
                store.logSymptoms(on: targetDate, symptoms: ordered, notes: notes)
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).symptoms {
                selectedSymptoms = Set(existing.symptoms)
                notes = existing.notes
            }
        }
    }
}
