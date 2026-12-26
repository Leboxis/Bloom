import SwiftUI

struct CalendarView: View {
    @Environment(CycleStore.self) private var store

    var body: some View {
        Group {
            switch store.settings.calendarStyle {
            case .BloomNative:
                BloomCalendarView()
            case .editorialReference:
                ReferenceCalendarView()
            }
        }
    }
}

struct CalendarMonthDescriptor: Identifiable, Hashable {
    let id: String
    let year: Int
    let month: Int
    let firstDayOfMonth: Date
    let days: [Date?]

    static func generateMonths(
        around referenceDate: Date,
        pastMonths: Int = 6,
        futureMonths: Int = 12,
        calendar: Calendar
    ) -> [CalendarMonthDescriptor] {
        var isoCalendar = calendar
        isoCalendar.firstWeekday = 2 // Monday

        let currentComponents = isoCalendar.dateComponents([.year, .month], from: referenceDate)
        guard let anchorMonth = isoCalendar.date(from: currentComponents) else { return [] }

        return (-pastMonths...futureMonths).compactMap { offset in
            guard let monthStart = isoCalendar.date(byAdding: .month, value: offset, to: anchorMonth),
                  let dayRange = isoCalendar.range(of: .day, in: .month, for: monthStart) else {
                return nil
            }
            let comps = isoCalendar.dateComponents([.year, .month], from: monthStart)
            let year = comps.year ?? 2026
            let month = comps.month ?? 1

            let weekday = isoCalendar.component(.weekday, from: monthStart)
            // Monday = 0 ... Sunday = 6
            let leadingBlanks = (weekday + 5) % 7

            var cells: [Date?] = Array(repeating: nil, count: leadingBlanks)
            for day in dayRange {
                if let date = isoCalendar.date(byAdding: .day, value: day - 1, to: monthStart) {
                    cells.append(date)
                }
            }

            return CalendarMonthDescriptor(
                id: String(format: "%04d-%02d", year, month),
                year: year,
                month: month,
                firstDayOfMonth: monthStart,
                days: cells
            )
        }
    }
}
