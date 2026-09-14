import Foundation
import SwiftData

@Observable
final class HabitsViewModel {
    var habits: [Habit] = []
    var showArchived: Bool = false

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
    }

    func load() {
        var descriptor: FetchDescriptor<Habit>
        if showArchived {
            descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.createdAt)])
        } else {
            descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { $0.archivedAt == nil },
                sortBy: [SortDescriptor(\.createdAt)]
            )
        }
        habits = (try? modelContext.fetch(descriptor)) ?? []
    }

    func addHabit(name: String, pointValue: Int = 1) {
        let habit = Habit(name: name)
        modelContext.insert(habit)
        let version = HabitVersion(
            habitId: habit.id,
            pointValue: pointValue,
            validFrom: DateUtils.today
        )
        modelContext.insert(version)
        try? modelContext.save()
        load()
    }

    func updateName(_ habit: Habit, to newName: String) {
        habit.name = newName
        try? modelContext.save()
        load()
    }

    func setPointValue(_ habit: Habit, to newValue: Int) {
        let newValue = max(0, newValue)
        let today = DateUtils.today
        let habitId = habit.id
        let descriptor = FetchDescriptor<HabitVersion>(
            predicate: #Predicate<HabitVersion> { $0.habitId == habitId }
        )
        let versions = (try? modelContext.fetch(descriptor)) ?? []
        if let current = versions.filter({ $0.validTo == nil }).first {
            current.validTo = today
        }
        let newVersion = HabitVersion(
            habitId: habit.id,
            pointValue: newValue,
            validFrom: today
        )
        modelContext.insert(newVersion)
        try? modelContext.save()
        load()
    }

    func currentPointValue(for habit: Habit) -> Int {
        let habitId = habit.id
        let descriptor = FetchDescriptor<HabitVersion>(
            predicate: #Predicate<HabitVersion> { $0.habitId == habitId }
        )
        let versions = (try? modelContext.fetch(descriptor)) ?? []
        return versions
            .filter { $0.validTo == nil }
            .max(by: { $0.validFrom < $1.validFrom })?
            .pointValue ?? 0
    }

    func archive(_ habit: Habit) {
        habit.archivedAt = Date()
        try? modelContext.save()
        load()
    }
}
