import SwiftUI

struct DataOptionsView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var lastPeriodDate: Date = Date()
    @State private var periodDuration: Int = 6
    @State private var cycleLength: Int = 30
    @State private var showDatePicker: Bool = false

    private var hasChanges: Bool {
        !store.engine.calendar.isDate(lastPeriodDate, inSameDayAs: store.settings.lastPeriodStartDate)
            || periodDuration != store.settings.periodDuration
            || cycleLength != store.settings.cycleLength
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Adjust your baseline cycle values. These are used for predictions until enough complete cycles have been logged.")
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(3)
                    .padding(.top, 4)

                // Card 1: Last Period Start Date
                VStack(spacing: 12) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showDatePicker.toggle()
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Last Period Start Date")
                                    .font(BloomTypography.caption)
                                    .foregroundStyle(BloomColors.textSecondary)

                                Text(formattedDate(lastPeriodDate))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(BloomColors.textPrimary)
                            }
                            Spacer()
                            Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(BloomColors.textTertiary)
                        }
                    }
                    .buttonStyle(.plain)

                    if showDatePicker {
                        Divider().overlay(BloomColors.borderSubtle)
                        DatePicker(
                            "Last Period Start Date",
                            selection: $lastPeriodDate,
                            in: ...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .tint(BloomColors.accentBleed)
                    }
                }
                .padding(16)
                .BloomCard(cornerRadius: BloomGeometry.ctaRadius)

                // Card 2: Period Duration
                stepperCard(
                    title: "Period Duration",
                    valueText: "\(periodDuration) days",
                    canDecrement: periodDuration > 2,
                    canIncrement: periodDuration < 14,
                    onDecrement: {
                        periodDuration -= 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    },
                    onIncrement: {
                        periodDuration += 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                )

                // Card 3: Cycle Length
                stepperCard(
                    title: "Cycle Length",
                    valueText: "\(cycleLength) days",
                    canDecrement: cycleLength > 21,
                    canIncrement: cycleLength < 45,
                    onDecrement: {
                        cycleLength -= 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    },
                    onIncrement: {
                        cycleLength += 1
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    }
                )

                // Info Card
                VStack(alignment: .leading, spacing: 6) {
                    Text("About These Values")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(BloomColors.textPrimary)

                    Text("After you log 3 complete cycles, Bloom automatically switches to calculating your cycle and period averages from your actual logged history.")
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                        .lineSpacing(3)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .BloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCardSecondary, showBorder: false)
                .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .top) {
            ZStack {
                HStack {
                    CircularActionButton(systemImage: "chevron.left", accessibilityLabel: "Back") {
                        dismiss()
                    }
                    Spacer()
                }
                Text("Data Options")
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: "Save Changes", isDisabled: !hasChanges) {
                store.updateCycleOptions(
                    lastPeriodStart: lastPeriodDate,
                    periodDuration: periodDuration,
                    cycleLength: cycleLength
                )
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
        .onAppear {
            lastPeriodDate = store.settings.lastPeriodStartDate
            periodDuration = store.settings.periodDuration
            cycleLength = store.settings.cycleLength
        }
    }

    private func stepperCard(
        title: String,
        valueText: String,
        canDecrement: Bool,
        canIncrement: Bool,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)

                Text(valueText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(BloomColors.textPrimary)
            }

            Spacer()

            HStack(spacing: 0) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(canDecrement ? BloomColors.textPrimary : BloomColors.textTertiary)
                        .frame(width: 37, height: 34)
                }
                .buttonStyle(.plain)
                .disabled(!canDecrement)
                .accessibilityLabel("Decrease \(title)")

                Rectangle()
                    .fill(BloomColors.borderSubtle)
                    .frame(width: 1, height: 18)

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(canIncrement ? BloomColors.textPrimary : BloomColors.textTertiary)
                        .frame(width: 37, height: 34)
                }
                .buttonStyle(.plain)
                .disabled(!canIncrement)
                .accessibilityLabel("Increase \(title)")
            }
            .frame(width: 76, height: 34)
            .background(BloomColors.bgCardSecondary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(16)
        .BloomCard(cornerRadius: BloomGeometry.ctaRadius)
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }
}
