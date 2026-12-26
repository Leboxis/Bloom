import Foundation

struct BloomDateRange: Equatable, Sendable {
    let start: Date
    let end: Date

    init(start: Date, end: Date) {
        self.start = min(start, end)
        self.end = max(start, end)
    }

    func contains(_ date: Date) -> Bool {
        date >= start && date <= end
    }
}
