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
                    CalendarLegendView(lang: store.language, theme: .reference)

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
                                highlightOvulation: true,
                                predictionsEnabled: store.predictionsEnabled
                            ),
                            record: store.record(for: date),
                            isToday: store.engine.calendar.isDate(date, inSameDayAs: store.today),
                            lang: store.language
                        )
                        .onTapGesture {
                            HapticManager.selection(enabled: store.settings.hapticsEnabled)
                            selectedDate = SelectedDateWrapper(date: date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 56)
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
    let isToday: Bool
    let lang: AppLanguage

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                CalendarDaySymbolView(
                    state: state,
                    theme: .reference,
                    size: 38,
                    isToday: isToday
                )

                Text(dayNumber)
                    .font(.system(size: 18, weight: textWeight))
                    .foregroundStyle(digitColor)
            }
            .frame(width: 42, height: 42)
            .overlay(alignment: .top) {
                if isToday {
                    Text("AUJ.")
                        .font(BloomTypography.overline)
                        .bold()
                        .foregroundStyle(BloomColors.ReferenceCalendar.primaryText)
                        .offset(y: -15)
                }
            }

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
        .frame(height: 56)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityText))
        .accessibilityAddTraits(.isButton)
    }

    private var digitColor: Color {
        switch state {
        case .loggedPeriod:
            return Color.white
        case .predictedPeriod:
            return BloomColors.ReferenceCalendar.periodCoral
        case .predictedFertile, .ovulation:
            return BloomColors.ReferenceCalendar.fertileTeal
        case .today, .normal, .future:
            return BloomColors.ReferenceCalendar.primaryText
        }
    }

    private var textWeight: Font.Weight {
        if isToday || state == .today || state == .ovulation {
            return .bold
        }
        if state == .loggedPeriod || state == .predictedPeriod {
            return .semibold
        }
        return .regular
    }

    private var accessibilityText: String {
        let todayPrefix = isToday && state != .today
            ? L10n.t("Today", fr: "Aujourd’hui", lang: lang) + ". "
            : ""
        let stateLabel: String
        if let ovulation = record.ovulation {
            let clue = "\(L10n.t("Ovulation clue", fr: "Indice d’ovulation", lang: lang)) · \(ovulation.method.localizedTitle(lang: lang))"
            stateLabel = record.period == nil ? clue : "\(state.accessibilityLabel(lang: lang)) · \(clue)"
        } else {
            stateLabel = state.accessibilityLabel(lang: lang)
        }
        return "\(todayPrefix)\(L10n.formatFullDate(date, lang: lang)). \(stateLabel)"
    }
}
