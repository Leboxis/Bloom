import SwiftUI

struct AnalyticsView: View {
    @Environment(CycleStore.self) private var store

    @State private var selectedRange: AnalyticsTimeRange = .sixMonths
    @State private var showingHistorySheet: HistoryType?

    enum HistoryType: Identifiable {
        case cycle
        case period
        var id: Int { hashValue }
    }

    var body: some View {
        let snapshot = store.analytics(for: selectedRange)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerSection

                segmentedRangeControl

                if !snapshot.hasEnoughCyclesForPredictions {
                    insufficientDataBanner
                }

                averageCycleSection(snapshot: snapshot)

                kpiGrid(snapshot: snapshot)

                upcomingSection(snapshot: snapshot)

                periodInsightsSection(snapshot: snapshot)

                historySection(snapshot: snapshot)

                loggingActivitySection(snapshot: snapshot)

                Text("Analytics improve as you log more data.")
                    .font(BloomTypography.micro)
                    .foregroundStyle(BloomColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 6)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .sheet(item: $showingHistorySheet) { type in
            CycleHistoryDetailSheet(type: type, snapshot: snapshot)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Personal cycle insights")
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)

            Text("My Analytics")
                .font(BloomTypography.analyticsTitle)
                .foregroundStyle(BloomColors.textPrimary)
        }
    }

    // MARK: - Custom Segmented Control

    private var segmentedRangeControl: some View {
        HStack(spacing: 4) {
            ForEach(AnalyticsTimeRange.allCases) { range in
                let isSelected = selectedRange == range
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedRange = range
                    }
                    HapticManager.selection(enabled: store.settings.hapticsEnabled)
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? BloomColors.textPrimary : BloomColors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            isSelected ? BloomColors.bgCard : Color.clear,
                            in: Capsule()
                        )
                        .shadow(
                            color: isSelected ? Color.black.opacity(0.06) : .clear,
                            radius: 4,
                            x: 0,
                            y: 2
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(BloomColors.bgCardSecondary, in: Capsule())
    }

    // MARK: - Warning Banner

    private var insufficientDataBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle")
                .font(.system(size: 16))
                .foregroundStyle(BloomColors.textSecondary)
                .padding(.top, 1)

            Text("Log at least 3 complete cycles to unlock personalized averages. Current insights are based on your cycle settings.")
                .font(BloomTypography.caption)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .BloomCard(cornerRadius: BloomGeometry.ctaRadius, fill: BloomColors.bgCardSecondary, showBorder: false)
    }

    // MARK: - Average Cycle Donut Card

    private func averageCycleSection(snapshot: AnalyticsSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Average Cycle")
                .font(BloomTypography.sectionTitle)
                .foregroundStyle(BloomColors.textPrimary)

            CycleDonutView(
                bleedDays: snapshot.averagePeriodDuration,
                follicularDays: snapshot.follicularDuration,
                lutealDays: snapshot.lutealDuration
            )
            .padding(24)
            .frame(maxWidth: .infinity)
            .BloomCard(cornerRadius: BloomGeometry.analyticsCardRadius)
        }
    }

    // MARK: - 2-Column KPI Grid

    private func kpiGrid(snapshot: AnalyticsSnapshot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                IconBadgeView(systemImage: "chart.bar.fill", color: BloomColors.accentFertile)

                VStack(alignment: .leading, spacing: 2) {
                    Text(snapshot.cyclesTracked.map(String.init) ?? "--")
                        .font(BloomTypography.kpiLarge)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text("Cycles Tracked")
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)

            VStack(alignment: .leading, spacing: 12) {
                IconBadgeView(systemImage: "calendar", color: BloomColors.accentLuteal)

                VStack(alignment: .leading, spacing: 2) {
                    Text(formattedMonthYear(snapshot.trackingSince))
                        .font(BloomTypography.kpiMedium)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text("Tracking Since")
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
    }

    // MARK: - Grouped List Sections

    private func upcomingSection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: "Upcoming") {
            HStack {
                Text("Next Period")
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(snapshot.daysUntilNextPeriod == 0 ? "Today" : "In \(snapshot.daysUntilNextPeriod) days")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.accentBleed)
                    Text("est. \(formattedRange(start: snapshot.nextPeriodStart, end: snapshot.nextPeriodEnd))")
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            HStack {
                Text("Next Fertile Window")
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(snapshot.daysUntilNextFertile == 0 ? "Today" : "In \(snapshot.daysUntilNextFertile) days")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.accentFertile)
                    Text("est. \(formattedRange(start: snapshot.nextFertileStart, end: snapshot.nextFertileEnd))")
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }

    private func periodInsightsSection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: "Period Insights") {
            HStack {
                Text("Most Common Flow")
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(BloomColors.accentBleed)
                        .frame(width: 8, height: 8)
                    Text(snapshot.mostCommonFlow?.title ?? "--")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(BloomColors.textPrimary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            metricRow(label: "Heavy Flow Days", value: "\(snapshot.heavyFlowDays)")

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            metricRow(label: "Extra Heavy Flow Days", value: "\(snapshot.extraHeavyFlowDays)")
        }
    }

    private func historySection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: "Cycle & Period History") {
            Button {
                showingHistorySheet = .cycle
            } label: {
                HStack {
                    Text("Average Cycle")
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                    Spacer()
                    Text("\(snapshot.averageCycleLength) days")
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)

            Button {
                showingHistorySheet = .period
            } label: {
                HStack {
                    Text("Average Period")
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                    Spacer()
                    Text("\(snapshot.averagePeriodDuration) days")
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(BloomColors.textTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
        }
    }

    private func loggingActivitySection(snapshot: AnalyticsSnapshot) -> some View {
        groupedSection(title: "Logging Activity") {
            metricRow(label: "Period Days Logged", value: "\(snapshot.periodDaysLogged)")
            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)
            metricRow(label: "Symptom Logs", value: "\(snapshot.symptomLogsCount)")
            Divider().overlay(BloomColors.borderSubtle).padding(.leading, 16)
            metricRow(label: "Intimacy Logs", value: "\(snapshot.intimacyLogsCount)")
        }
    }

    private func groupedSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(BloomTypography.sectionTitle)
                .foregroundStyle(BloomColors.textPrimary)

            VStack(spacing: 0) {
                content()
            }
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
    }

    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(BloomColors.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    // MARK: - Formatters

    private func formattedMonthYear(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: date)
    }

    private func formattedRange(start: Date, end: Date) -> String {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "d"
        let endFormatter = DateFormatter()
        endFormatter.dateFormat = "d MMM"
        let sameMonth = store.engine.calendar.isDate(start, equalTo: end, toGranularity: .month)
        if sameMonth {
            return "\(dayFormatter.string(from: start))â€“\(endFormatter.string(from: end))"
        } else {
            return "\(endFormatter.string(from: start))â€“\(endFormatter.string(from: end))"
        }
    }
}

struct CycleHistoryDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let type: AnalyticsView.HistoryType
    let snapshot: AnalyticsSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                Spacer()
            }
            .padding(.top, 8)

            Text(type == .cycle ? "Cycle History" : "Period History")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text(type == .cycle ? "Current Average" : "Current Period Average")
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
                Text(type == .cycle ? "\(snapshot.averageCycleLength) days" : "\(snapshot.averagePeriodDuration) days")
                    .font(BloomTypography.kpiLarge)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)

            Text("As you record additional cycles, your historical chart and cycle-by-cycle breakdown will appear here.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(4)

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
