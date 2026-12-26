import SwiftUI

struct BloomCalendarView: View {
    @Environment(CycleStore.self) private var store

    @State private var selectedDate: SelectedDateWrapper?
    @State private var hasScrolledToToday = false

    private let weekdaySymbols = ["M", "T", "W", "T", "F", "S", "S"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var months: [CalendarMonthDescriptor] {
        CalendarMonthDescriptor.generateMonths(
            around: store.today,
            pastMonths: 6,
            futureMonths: 12,
            calendar: store.engine.calendar
        )
    }

    private var currentMonthID: String {
        let comps = store.engine.calendar.dateComponents([.year, .month], from: store.today)
        return String(format: "%04d-%02d", comps.year ?? 2026, comps.month ?? 1)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 32) {
                    ForEach(months) { month in
                        monthSection(month)
                            .id(month.id)
                    }
                }
                .padding(.horizontal, BloomGeometry.horizontalPadding)
                .padding(.top, 96) // Space for floating legend pill
                .padding(.bottom, 40)
            }
            .background(BloomColors.bgCanvas.ignoresSafeArea())
            .overlay(alignment: .top) {
                floatingLegendPill
                    .padding(.horizontal, BloomGeometry.horizontalPadding)
                    .padding(.top, 8)
            }
            .onAppear {
                guard !hasScrolledToToday else { return }
                hasScrolledToToday = true
                proxy.scrollTo(currentMonthID, anchor: .top)
            }
        }
        .sheet(item: $selectedDate) { wrapper in
            DayDetailSheet(date: wrapper.date)
        }
    }

    // MARK: - Floating Translucent Legend Pill

    private var floatingLegendPill: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                legendItem(label: "Period") {
                    Circle()
                        .fill(BloomColors.accentBleed)
                        .frame(width: 8, height: 8)
                }
                legendItem(label: "Fertile Window") {
                    Circle()
                        .fill(BloomColors.accentFertile)
                        .frame(width: 8, height: 8)
                }
            }
            HStack(spacing: 16) {
                legendItem(label: "Logged") {
                    Circle()
                        .fill(BloomColors.textPrimary)
                        .frame(width: 8, height: 8)
                }
                legendItem(label: "Intimacy") {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(BloomColors.accentIntimacy)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(BloomColors.borderSubtle, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func legendItem<Icon: View>(label: String, @ViewBuilder icon: () -> Icon) -> some View {
        HStack(spacing: 6) {
            icon()
            Text(label)
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Month Grid

    private func monthSection(_ month: CalendarMonthDescriptor) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(formattedMonthTitle(month.firstDayOfMonth))
                .font(BloomTypography.monthTitle)
                .foregroundStyle(BloomColors.textPrimary)

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 4)
                }

                ForEach(Array(month.days.enumerated()), id: \.offset) { _, maybeDate in
                    if let date = maybeDate {
                        BloomDayCellView(
                            date: date,
                            state: store.engine.dayState(
                                for: date,
                                today: store.today,
                                settings: store.settings,
                                records: store.records
                            ),
                            record: store.record(for: date)
                        )
                        .onTapGesture {
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                            selectedDate = SelectedDateWrapper(date: date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 46)
                    }
                }
            }
        }
    }

    private func formattedMonthTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

struct BloomDayCellView: View {
    let date: Date
    let state: CalendarDayVisualState
    let record: DayRecord

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                backgroundRing

                Text(dayNumber)
                    .font(.system(size: 15, weight: textWeight))
                    .foregroundStyle(textColor)
            }
            .frame(width: 36, height: 36)

            // Indicators below date
            HStack(spacing: 3) {
                if record.hasNonPeriodLog && record.intimacy == nil {
                    Circle()
                        .fill(BloomColors.textPrimary)
                        .frame(width: 4, height: 4)
                } else if record.intimacy != nil {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(BloomColors.accentIntimacy)
                    if record.symptoms != nil || !record.notes.isEmpty {
                        Circle()
                            .fill(BloomColors.textPrimary)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 46)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var backgroundRing: some View {
        switch state {
        case .loggedPeriod:
            Circle()
                .fill(BloomColors.accentBleed)
        case .predictedPeriod:
            Circle()
                .stroke(
                    BloomColors.accentBleed,
                    style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])
                )
        case .predictedFertile, .ovulation:
            Circle()
                .stroke(
                    BloomColors.accentFertile.opacity(0.6),
                    style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])
                )
        case .today:
            Circle()
                .fill(BloomColors.textPrimary)
        case .normal, .future:
            Color.clear
        }
    }

    private var textColor: Color {
        switch state {
        case .loggedPeriod:
            return Color.white
        case .today:
            return BloomColors.ctaForeground
        case .future:
            return BloomColors.textTertiary
        case .normal, .predictedPeriod, .predictedFertile, .ovulation:
            return BloomColors.textPrimary
        }
    }

    private var textWeight: Font.Weight {
        switch state {
        case .today: return .semibold
        case .loggedPeriod: return .medium
        default: return .regular
        }
    }
}

struct SelectedDateWrapper: Identifiable {
    let id = UUID()
    let date: Date
}
