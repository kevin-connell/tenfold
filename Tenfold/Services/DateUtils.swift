import Foundation

enum DateUtils {
    private static let calendar = Calendar.current

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static var today: Date {
        startOfDay(Date())
    }

    static func isSameDay(_ lhs: Date, _ rhs: Date) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }

    static func totalDays(from startDate: Date, to endDate: Date) -> Int {
        let start = startOfDay(startDate)
        let end = startOfDay(endDate)
        guard start <= end else { return 0 }
        let components = calendar.dateComponents([.day], from: start, to: end)
        return (components.day ?? 0) + 1
    }

    static func daysSinceFirstEntry(firstEntryDate: Date) -> Int {
        totalDays(from: firstEntryDate, to: Date())
    }
}
