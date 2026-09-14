import Foundation
import SwiftData

@Observable
final class StatsViewModel {
    var runningTotal: Int = 0
    var dailyAverage: Double = 0
    var weeklyAverage: Double = 0
    var paceDelta: Int = 0
    var firstEntryDate: Date?
    var totalDays: Int = 0
    /// 7 rows (weekday) × 52 columns (weeks). Each cell is (date, points). Nil when cell is empty.
    var heatmapGrid: [[(date: Date, points: Int)?]] = []
    /// Weekly average (points per day) over time. Each element is (end date of week, average). Starts when user has a full 7 days.
    var weeklyAverageSeries: [(date: Date, weeklyAverage: Double)] = []
    /// Pace delta (actual − expected) as of each day from first entry to today.
    var paceDeltaSeries: [(date: Date, paceDelta: Int)] = []
    /// All-time daily average (points per day) as of each day from first entry to today.
    var allTimeAverageSeries: [(date: Date, dailyAverage: Double)] = []

    private let modelContext: ModelContext
    private let calendar = Calendar.current

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
    }

    func load() {
        let entries = fetchDayEntries()
        let versions = fetchHabitVersions()
        runningTotal = StatsEngine.runningTotal(
            dayEntries: entries,
            habitVersions: versions
        )
        firstEntryDate = entries.map(\.date).min().map { DateUtils.startOfDay($0) }
        totalDays = firstEntryDate.map { DateUtils.daysSinceFirstEntry(firstEntryDate: $0) } ?? 0
        dailyAverage = StatsEngine.dailyAverage(totalPoints: runningTotal, totalDays: max(1, totalDays))
        weeklyAverage = StatsEngine.weeklyAverage(dayEntries: entries, habitVersions: versions)
        paceDelta = StatsEngine.paceDelta(actualPoints: runningTotal, firstEntryDate: firstEntryDate)
        heatmapGrid = buildHeatmapGrid(entries: entries, versions: versions)
        weeklyAverageSeries = StatsEngine.weeklyAveragesOverTime(
            dayEntries: entries,
            habitVersions: versions,
            calendar: calendar
        )
        paceDeltaSeries = StatsEngine.paceDeltaOverTime(
            dayEntries: entries,
            habitVersions: versions,
            calendar: calendar
        )
        allTimeAverageSeries = StatsEngine.allTimeAverageOverTime(
            dayEntries: entries,
            habitVersions: versions,
            calendar: calendar
        )
    }

    /// Builds 7×N grid: row = weekday (0=Sun … 6=Sat), col = calendar week.
    /// First column is the week containing the first entry; Sun–Thu before that day stay blank.
    private func buildHeatmapGrid(entries: [DayEntry], versions: [HabitVersion]) -> [[(date: Date, points: Int)?]] {
        let end = DateUtils.today
        let start: Date
        if let first = entries.map(\.date).min().map({ DateUtils.startOfDay($0) }) {
            start = first
        } else if let fallback = calendar.date(
            byAdding: .day,
            value: -StatsEngine.heatmapDays + 1,
            to: end
        ) {
            start = fallback
        } else {
            return []
        }
        // Week starts on Sunday; weekStart is the Sunday on or before start
        let weekdayOneBased = calendar.component(.weekday, from: start)
        guard let weekStart = calendar.date(byAdding: .day, value: -(weekdayOneBased - 1), to: start) else {
            return []
        }
        let daysSpan = calendar.dateComponents([.day], from: weekStart, to: end).day ?? 0
        let cols = daysSpan < 0 ? 0 : (daysSpan / 7) + 1
        var grid: [[(date: Date, points: Int)?]] = (0 ..< 7).map { _ in (0 ..< cols).map { _ in nil } }
        let data = StatsEngine.heatmapData(
            from: start,
            to: end,
            dayEntries: entries,
            habitVersions: versions,
            calendar: calendar
        )
        for item in data {
            let daysFromWeekStart = calendar.dateComponents([.day], from: weekStart, to: item.date).day ?? 0
            let col = daysFromWeekStart / 7
            let row = calendar.component(.weekday, from: item.date) - 1
            if row >= 0, row < 7, col >= 0, col < cols {
                grid[row][col] = (date: item.date, points: item.points)
            }
        }
        return grid
    }

    private func fetchDayEntries() -> [DayEntry] {
        var descriptor = FetchDescriptor<DayEntry>(sortBy: [SortDescriptor(\.date)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchHabitVersions() -> [HabitVersion] {
        (try? modelContext.fetch(FetchDescriptor<HabitVersion>())) ?? []
    }
}
