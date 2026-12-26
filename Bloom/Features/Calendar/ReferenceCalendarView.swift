import SwiftUI

/// Pixel-faithful reproduction of the French editorial reference calendar (IMG_8233.JPG):
/// pure white background, centered French month title, coral filled period circles,
/// teal fertile numbers, 16-dot ovulation circle, "AUJ." over today, and red heart + grey dot badges.
struct ReferenceCalendarView: View {
    @Environment(CycleStore.self) private var store

    @State private var selectedDate: SelectedDateWrapper?
    @State private var hasScrolledToToday = false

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
                LazyVStack(spacing: 44) {
                    ForEach(months) { month in
                        referenceMonthSection(month)
                            .id(month.id)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 40)
            }
            .background(BloomColors.ReferenceCalendar.background.ignoresSafeArea())
            .onAppear {
                guard !hasScrolledToToday else { return }
                hasScrolledToToday = true
                proxy.scrollTo(currentMonthID, anchor: .top)
            }
        }
        .preferredColorScheme(.light)
        .sheet(item: $selectedDate) { wrapper in
            DayDetailSheet(date: wrapper.date)
        }
    }

    private func referenceMonthSection(_ month: CalendarMonthDescriptor) -> some View {
        VStack(spacing: 26) {
            Text(frenchMonthTitle(month.firstDayOfMonth))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(BloomColors.ReferenceCalendar.primaryText)
                .frame(maxWidth: .infinity, alignment: .center)

            LazyVGrid(columns: columns, spacing: 32) {
                ForEach(Array(month.days.enumerated()), id: \.offset) { _, maybeDate in
                    if let date = maybeDate {
                        ReferenceDayCellView(
                            date: date,
                            state: store.engine.dayState(
                                for: date,
                                today: store.today,
                                settings: store.settings,
                                records: store.records,
                                highlightOvulation: true
                            ),
                            record: store.record(for: date)
                        )
                        .onTapGesture {
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                            selectedDate = SelectedDateWrapper(date: date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 54)
                    }
                }
            }
        }
    }

    private func frenchMonthTitle(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "LLLL"
        return formatter.string(from: date).capitalized
    }
}

struct ReferenceDayCellView: View {
    let date: Date
    let state: CalendarDayVisualState
    let record: DayRecord

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                if state == .loggedPeriod {
                    Circle()
                        .fill(BloomColors.ReferenceCalendar.periodCoral)
                        .frame(width: 38, height: 38)
                } else if state == .predictedPeriod {
                    Circle()
                        .stroke(
                            BloomColors.ReferenceCalendar.periodCoral,
                            style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])
                        )
                        .frame(width: 38, height: 38)
                } else if state == .ovulation {
                    // 16 evenly spaced round dots around a 38pt circle
                    Circle()
                        .stroke(
                            BloomColors.ReferenceCalendar.fertileTeal,
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 7.36])
                        )
                        .frame(width: 38, height: 38)
                }

                Text(dayNumber)
                    .font(.system(size: 18, weight: state == .today ? .bold : .regular))
                    .foregroundStyle(digitColor)
            }
            .frame(width: 38, height: 38)
            .overlay(alignment: .top) {
                if state == .today {
                    Text("AUJ.")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(BloomColors.ReferenceCalendar.primaryText)
                        .offset(y: -15)
                }
            }

            // Indicators under date: red heart + grey dot, or single grey dot
            HStack(spacing: 3) {
                if record.intimacy != nil {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(BloomColors.ReferenceCalendar.intimacyHeart)
                }
                if record.hasNonPeriodLog || record.period != nil {
                    Circle()
                        .fill(BloomColors.ReferenceCalendar.loggedDot)
                        .frame(width: 6, height: 6)
                }
            }
            .frame(height: 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .contentShape(Rectangle())
    }

    private var digitColor: Color {
        switch state {
        case .loggedPeriod:
            return Color.white
        case .predictedFertile, .ovulation:
            return BloomColors.ReferenceCalendar.fertileTeal
        case .today, .normal, .future, .predictedPeriod:
            return BloomColors.ReferenceCalendar.primaryText
        }
    }
}
