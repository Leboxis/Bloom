import SwiftUI

struct DayDetailSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let date: Date

    @State private var activeLogSheet: LogAction?

    enum LogAction: Identifiable {
        case period, intimacy, symptoms, note
        var id: Int { hashValue }
    }

    var body: some View {
        let record = store.record(for: date)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                        dismiss()
                    }
                    Spacer()
                }
                .padding(.top, 8)

                Text(formattedDate)
                    .font(BloomTypography.modalHeader)
                    .foregroundStyle(BloomColors.textPrimary)

                // Logged entries summary
                VStack(alignment: .leading, spacing: 12) {
                    if !record.hasAnyLog {
                        Text("Nothing logged for this day yet.")
                            .font(BloomTypography.bodySmall)
                            .foregroundStyle(BloomColors.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .BloomCard(cornerRadius: BloomGeometry.rowRadius)
                    } else {
                        if let period = record.period {
                            summaryRow(
                                icon: "drop.fill",
                                accent: BloomColors.accentBleed,
                                title: "Period Â· \(period.flow.title)",
                                subtitle: period.notes.isEmpty ? nil : period.notes
                            )
                        }
                        if let intimacy = record.intimacy {
                            let detail = intimacy.experiencedPain
                                ? "\(intimacy.protection.title) Â· Experienced Pain"
                                : intimacy.protection.title
                            summaryRow(
                                icon: "heart.fill",
                                accent: BloomColors.accentIntimacy,
                                title: "Intimacy Â· \(detail)",
                                subtitle: intimacy.notes.isEmpty ? nil : intimacy.notes
                            )
                        }
                        if let symptoms = record.symptoms {
                            summaryRow(
                                icon: "list.clipboard.fill",
                                accent: BloomColors.accentInfo,
                                title: "Symptoms",
                                subtitle: symptoms.symptoms.map(\.rawValue).joined(separator: ", ")
                            )
                        }
                        ForEach(record.notes) { note in
                            summaryRow(
                                icon: "doc.text.fill",
                                accent: BloomColors.accentNote,
                                title: "Note",
                                subtitle: note.text
                            )
                        }
                    }
                }

                // Quick log actions for this date
                VStack(alignment: .leading, spacing: 10) {
                    Text("Log for this day")
                        .font(BloomTypography.sectionTitle)
                        .foregroundStyle(BloomColors.textPrimary)

                    HStack(spacing: 10) {
                        quickButton("Period", icon: "drop.fill", color: BloomColors.accentBleed) {
                            activeLogSheet = .period
                        }
                        quickButton("Intimacy", icon: "heart.fill", color: BloomColors.accentIntimacy) {
                            activeLogSheet = .intimacy
                        }
                    }

                    HStack(spacing: 10) {
                        quickButton("Symptoms", icon: "list.clipboard.fill", color: BloomColors.accentInfo) {
                            activeLogSheet = .symptoms
                        }
                        quickButton("Note", icon: "doc.text.fill", color: BloomColors.accentNote) {
                            activeLogSheet = .note
                        }
                    }
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .sheet(item: $activeLogSheet) { action in
            switch action {
            case .period: LogPeriodSheet(targetDate: date)
            case .intimacy: LogIntimacySheet(targetDate: date)
            case .symptoms: LogSymptomsSheet(targetDate: date)
            case .note: LogNoteSheet(targetDate: date)
            }
        }
    }

    private func summaryRow(icon: String, accent: Color, title: String, subtitle: String?) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadgeView(systemImage: icon, color: accent)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(BloomColors.textPrimary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(BloomTypography.bodySmall)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            Spacer()
        }
        .padding(14)
        .BloomCard(cornerRadius: BloomGeometry.rowRadius)
    }

    private func quickButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .BloomCard(cornerRadius: BloomGeometry.chipRadius)
        }
        .buttonStyle(.plain)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: date)
    }
}
