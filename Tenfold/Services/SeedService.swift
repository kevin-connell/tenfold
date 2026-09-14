import Foundation
import SwiftData

enum SeedService {
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        return f
    }()

    struct SeedHabit: Decodable {
        let name: String
        let pointValue: Int
        let icon: String?
    }

    struct SeedDayEntry: Decodable {
        let date: String
        let completed: [String]
    }

    /// Seeds the database from bundled seedHabits.json and seedDayEntries.json if the store has no habits.
    static func seedIfNeeded(context: ModelContext) throws {
        let descriptor = FetchDescriptor<Habit>()
        let existing = try context.fetch(descriptor)
        guard existing.isEmpty else { return }

        guard let habitsURL = Bundle.main.url(forResource: "seedHabits", withExtension: "json"),
              let entriesURL = Bundle.main.url(forResource: "seedDayEntries", withExtension: "json")
        else {
            return
        }

        let habitsData = try Data(contentsOf: habitsURL)
        let dayEntriesData = try Data(contentsOf: entriesURL)

        let seedHabits = try JSONDecoder().decode([SeedHabit].self, from: habitsData)
        let seedDayEntries = try JSONDecoder().decode([SeedDayEntry].self, from: dayEntriesData)

        let validFrom = earliestDate(from: seedDayEntries) ?? DateUtils.startOfDay(Date())

        var nameToHabitId: [String: UUID] = [:]

        for sh in seedHabits {
            let habit = Habit(name: sh.name, icon: sh.icon ?? "star.fill", createdAt: validFrom)
            context.insert(habit)
            let version = HabitVersion(
                habitId: habit.id,
                pointValue: sh.pointValue,
                validFrom: validFrom,
                validTo: nil
            )
            context.insert(version)
            nameToHabitId[sh.name] = habit.id
        }

        for se in seedDayEntries {
            guard let date = dateFormatter.date(from: se.date) else { continue }
            let dayStart = DateUtils.startOfDay(date)
            let habitIDs = se.completed.compactMap { nameToHabitId[$0] }
            let entry = DayEntry(date: dayStart, completedHabitIDs: habitIDs)
            context.insert(entry)
        }

        try context.save()
    }

    private static func earliestDate(from entries: [SeedDayEntry]) -> Date? {
        var earliest: Date?
        for e in entries {
            guard let d = dateFormatter.date(from: e.date) else { continue }
            let start = DateUtils.startOfDay(d)
            if earliest == nil || start < earliest! {
                earliest = start
            }
        }
        return earliest
    }
}
