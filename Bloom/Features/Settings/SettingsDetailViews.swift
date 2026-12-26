import SwiftUI
import UIKit

struct AppMessagesSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                Spacer()
            }
            .padding(.top, 8)

            Text("App Messages")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome to Bloom")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(BloomColors.textPrimary)

                Text("Your cycle data is stored exclusively on this device. No cloud servers, no tracking, no accounts.")
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(3)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)

            Spacer()

            PrimaryCTAButton(title: "Done") {
                dismiss()
            }
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .padding(.bottom, 16)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}

struct CalendarStylePickerView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Choose how the Calendar tab renders your cycle, fertile window, and logged days.")
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .padding(.top, 4)

                ForEach(CalendarVisualStyle.allCases) { style in
                    let isSelected = store.settings.calendarStyle == style
                    Button {
                        store.settings.calendarStyle = style
                        store.save()
                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                    } label: {
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(style.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(BloomColors.textPrimary)
                                Text(style.subtitle)
                                    .font(BloomTypography.caption)
                                    .foregroundStyle(BloomColors.textSecondary)
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .stroke(isSelected ? BloomColors.accentBleed : BloomColors.borderSubtle, lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                                if isSelected {
                                    Circle()
                                        .fill(BloomColors.accentBleed)
                                        .frame(width: 12, height: 12)
                                }
                            }
                        }
                        .padding(16)
                        .BloomCard(cornerRadius: BloomGeometry.ctaRadius)
                    }
                    .buttonStyle(.plain)
                }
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
                Text("Calendar Style")
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
    }
}

struct ExportBackupSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var copied = false

    var body: some View {
        let json = store.exportJSONString()

        VStack(alignment: .leading, spacing: 16) {
            HStack {
                CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                Spacer()
            }
            .padding(.top, 8)

            Text("Export My Data")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text("Your complete on-device backup in portable JSON format.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)

            ScrollView {
                Text(json)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(BloomColors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
            }
            .BloomCard(cornerRadius: BloomGeometry.rowRadius)

            HStack(spacing: 12) {
                ShareLink(item: json) {
                    Text("Share Backup")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(BloomColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: BloomGeometry.ctaHeight)
                        .BloomCard(cornerRadius: BloomGeometry.ctaRadius)
                }

                PrimaryCTAButton(title: copied ? "Copied" : "Copy JSON") {
                    UIPasteboard.general.string = json
                    copied = true
                    HapticManager.notification(.success, enabled: store.settings.hapticsEnabled)
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}

struct DoctorsReportSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let snapshot = store.analytics(for: .twelveMonths)
        let summaryText = """
        Bloom â€” Personal Cycle Summary
        Average Cycle Length: \(snapshot.averageCycleLength) days
        Average Period Duration: \(snapshot.averagePeriodDuration) days
        Period Days Logged: \(snapshot.periodDaysLogged)
        Heavy Flow Days: \(snapshot.heavyFlowDays)
        Extra Heavy Flow Days: \(snapshot.extraHeavyFlowDays)
        Symptom Logs: \(snapshot.symptomLogsCount)
        """

        VStack(alignment: .leading, spacing: 18) {
            HStack {
                CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                Spacer()
            }
            .padding(.top, 8)

            Text("Doctor's Report")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text(summaryText)
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textPrimary)
                .lineSpacing(5)
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .BloomCard(cornerRadius: BloomGeometry.cardRadius)

            Spacer()

            ShareLink(item: summaryText) {
                Text("Share Report")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(BloomColors.ctaForeground)
                    .frame(maxWidth: .infinity)
                    .frame(height: BloomGeometry.ctaHeight)
                    .background(
                        BloomColors.textPrimary,
                        in: RoundedRectangle(cornerRadius: BloomGeometry.ctaRadius, style: .continuous)
                    )
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, BloomGeometry.horizontalPadding)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
    }
}

struct AboutBloomView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            BloomLogoBadge(size: 64)

            Text("Bloom")
                .font(BloomTypography.sheetTitle)
                .foregroundStyle(BloomColors.textPrimary)

            Text("Version 1.0 Â· 100% On-Device")
                .font(BloomTypography.caption)
                .foregroundStyle(BloomColors.textSecondary)

            Text("Private, calm, and transparent cycle tracking built with zero cloud dependencies.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)

            Spacer()
        }
        .frame(maxWidth: .infinity)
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
                Text("About Bloom")
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
    }
}
