import Foundation
import SwiftData

@Observable
final class HabitsViewModel {
    var habits: [Habit] = []
    var showArchived = false

    private var revisions: [HabitRevision] = []
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
    }

    func load() {
        let descriptor: FetchDescriptor<Habit>
        if showArchived {
            descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.createdAt)])
        } else {
            descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { $0.archivedAt == nil },
                sortBy: [SortDescriptor(\.createdAt)]
            )
        }
        habits = modelContext.fetchReporting(descriptor)
        revisions = modelContext.fetchReporting(
            FetchDescriptor<HabitRevision>(sortBy: [SortDescriptor(\.effectiveFrom)])
        )
    }

    func addHabit(name: String, pointValue: Int = 1, icon: String = "star.fill") {
        let today = DateUtils.today
        let habit = Habit(name: name, icon: icon, createdAt: today)
        modelContext.insert(habit)
        modelContext.insert(HabitRevision(
            habitId: habit.id,
            name: name,
            icon: icon,
            pointValue: max(0, pointValue),
            effectiveFrom: today
        ))
        saveAndReload()
    }

    /// Updates today's revision in place, or creates a revision effective today.
    /// Earlier calendar days always resolve to an earlier revision.
    func updateHabit(_ habit: Habit, name: String, pointValue: Int) {
        let today = DateUtils.today
        let value = max(0, pointValue)
        let current = currentRevision(for: habit)

        if let todayRevision = revisions.first(where: {
            $0.habitId == habit.id && DateUtils.isSameDay($0.effectiveFrom, today)
        }) {
            todayRevision.name = name
            todayRevision.pointValue = value
        } else {
            modelContext.insert(HabitRevision(
                habitId: habit.id,
                name: name,
                details: current?.details ?? "",
                examples: current?.examples ?? [],
                icon: current?.icon ?? habit.icon,
                pointValue: value,
                effectiveFrom: today
            ))
        }

        habit.name = name
        saveAndReload()
    }

    func currentRevision(for habit: Habit) -> HabitRevision? {
        revisions
            .filter { $0.habitId == habit.id && $0.isEffective(on: DateUtils.today) }
            .max(by: { $0.effectiveFrom < $1.effectiveFrom })
    }

    func currentPointValue(for habit: Habit) -> Int {
        currentRevision(for: habit)?.pointValue ?? 0
    }

    func archive(_ habit: Habit) {
        habit.archivedAt = Date()
        saveAndReload()
    }

    private func saveAndReload() {
        modelContext.saveReporting()
        load()
    }
}
