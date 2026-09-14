import Foundation

enum StatsEngine {
    static let dailyTarget = 10

    /// Total points across all days, using HabitVersion valid for each day.
    static func runningTotal(
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar _: Calendar = .current
    ) -> Int {
        dayEntries.reduce(0) { sum, entry in
            sum + pointsForDay(
                date: entry.date,
                completedHabitIDs: entry.completedHabitIDs,
                habitVersions: habitVersions
            )
        }
    }

    /// Points for a single day using versions valid on that date.
    static func pointsForDay(
        date: Date,
        completedHabitIDs: [UUID],
        habitVersions: [HabitVersion]
    ) -> Int {
        let dayStart = DateUtils.startOfDay(date)
        return completedHabitIDs.reduce(0) { sum, habitId in
            let version = habitVersions
                .filter { $0.habitId == habitId }
                .filter { $0.validFrom <= dayStart && ($0.validTo == nil || $0.validTo! >= dayStart) }
                .max(by: { $0.validFrom < $1.validFrom })
            return sum + (version?.pointValue ?? 0)
        }
    }

    static func dailyAverage(totalPoints: Int, totalDays: Int) -> Double {
        guard totalDays > 0 else { return 0 }
        return Double(totalPoints) / Double(totalDays)
    }

    static func weeklyAverage(
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar: Calendar = .current
    ) -> Double {
        let now = Date()
        guard let weekStart = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) else {
            return 0
        }
        let entriesInWeek = dayEntries.filter { DateUtils.startOfDay($0.date) >= weekStart }
        let total = runningTotal(
            dayEntries: entriesInWeek,
            habitVersions: habitVersions,
            calendar: calendar
        )
        let daysCount = max(1, entriesInWeek.count)
        return Double(total) / Double(daysCount)
    }

    /// expectedPoints = totalDaysSinceFirstEntry * 10; paceDelta = actualPoints - expectedPoints
    static func paceDelta(
        actualPoints: Int,
        firstEntryDate: Date?
    ) -> Int {
        guard let first = firstEntryDate else { return 0 }
        let totalDays = DateUtils.daysSinceFirstEntry(firstEntryDate: first)
        let expectedPoints = totalDays * dailyTarget
        return actualPoints - expectedPoints
    }

    /// Heatmap tier for Phase 2: 0 → 0, 1–4 → 1, 5–7 → 2, 8–9 → 3, 10–14 → 4, 15+ → 5
    static func heatmapTier(for points: Int) -> Int {
        switch points {
        case 0: return 0
        case 1 ... 4: return 1
        case 5 ... 7: return 2
        case 8 ... 9: return 3
        case 10 ... 14: return 4
        default: return 5
        }
    }

    /// Returns (date, points) for each day in [startDate, endDate]. Days with no entry have 0 points.
    static func heatmapData(
        from startDate: Date,
        to endDate: Date,
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar: Calendar = .current
    ) -> [(date: Date, points: Int)] {
        var result: [(date: Date, points: Int)] = []
        let start = DateUtils.startOfDay(startDate)
        let end = DateUtils.startOfDay(endDate)
        guard start <= end else { return result }
        let entriesByDate = Dictionary(uniqueKeysWithValues: dayEntries.map { (DateUtils.startOfDay($0.date), $0) })
        var current = start
        while current <= end {
            let points: Int
            if let entry = entriesByDate[current] {
                points = pointsForDay(
                    date: entry.date,
                    completedHabitIDs: entry.completedHabitIDs,
                    habitVersions: habitVersions
                )
            } else {
                points = 0
            }
            result.append((date: current, points: points))
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }
        return result
    }

    /// Number of days to show in the heatmap (52 weeks).
    static let heatmapDays = 52 * 7

    /// Pace delta as of each day from first entry to today. Each point is (date, actualCumulative - expectedCumulative).
    static func paceDeltaOverTime(
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar: Calendar = .current
    ) -> [(date: Date, paceDelta: Int)] {
        guard let first = dayEntries.map(\.date).min().map({ DateUtils.startOfDay($0) }) else {
            return []
        }
        let today = DateUtils.today
        let dayByDay = heatmapData(
            from: first,
            to: today,
            dayEntries: dayEntries,
            habitVersions: habitVersions,
            calendar: calendar
        )
        var result: [(date: Date, paceDelta: Int)] = []
        var cumulative = 0
        for (i, item) in dayByDay.enumerated() {
            cumulative += item.points
            let daysCount = i + 1
            let expected = daysCount * dailyTarget
            result.append((date: item.date, paceDelta: cumulative - expected))
        }
        return result
    }

    /// All-time daily average as of each day from first entry to today. Each point is (date, cumulativePoints / daysSoFar).
    static func allTimeAverageOverTime(
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar: Calendar = .current
    ) -> [(date: Date, dailyAverage: Double)] {
        guard let first = dayEntries.map(\.date).min().map({ DateUtils.startOfDay($0) }) else {
            return []
        }
        let today = DateUtils.today
        let dayByDay = heatmapData(
            from: first,
            to: today,
            dayEntries: dayEntries,
            habitVersions: habitVersions,
            calendar: calendar
        )
        var result: [(date: Date, dailyAverage: Double)] = []
        var cumulative = 0
        for (i, item) in dayByDay.enumerated() {
            cumulative += item.points
            let daysCount = i + 1
            result.append((date: item.date, dailyAverage: Double(cumulative) / Double(daysCount)))
        }
        return result
    }

    /// Returns rolling 7-day average (points per day) for each day that has a full 7-day window.
    /// Each point is (date, average over that day and the previous 6). Smooth curve, one point per day.
    static func weeklyAveragesOverTime(
        dayEntries: [DayEntry],
        habitVersions: [HabitVersion],
        calendar: Calendar = .current
    ) -> [(date: Date, weeklyAverage: Double)] {
        guard let first = dayEntries.map(\.date).min().map({ DateUtils.startOfDay($0) }) else {
            return []
        }
        let today = DateUtils.today
        guard let firstWithFullWeek = calendar.date(byAdding: .day, value: 6, to: first),
              firstWithFullWeek <= today else {
            return []
        }
        let dayByDay = heatmapData(
            from: first,
            to: today,
            dayEntries: dayEntries,
            habitVersions: habitVersions,
            calendar: calendar
        )
        guard dayByDay.count >= 7 else { return [] }
        var result: [(date: Date, weeklyAverage: Double)] = []
        var sum = dayByDay.prefix(7).reduce(0) { $0 + $1.points }
        result.append((date: dayByDay[6].date, weeklyAverage: Double(sum) / 7.0))
        for i in 7 ..< dayByDay.count {
            sum -= dayByDay[i - 7].points
            sum += dayByDay[i].points
            result.append((date: dayByDay[i].date, weeklyAverage: Double(sum) / 7.0))
        }
        return result
    }
}
