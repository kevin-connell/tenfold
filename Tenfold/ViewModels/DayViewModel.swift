import Foundation
import SwiftData

@Observable
final class DayViewModel {
    var habits: [Habit] = []
    var dayEntry: DayEntry?
    var selectedDate: Date
    var totalPoints: Int = 0
    /// Earliest date that has a DayEntry (for bounding the day strip).
    var firstEntryDate: Date?

    private let modelContext: ModelContext
    private let calendar = Calendar.current

    init(modelContext: ModelContext, selectedDate: Date = Date()) {
        self.modelContext = modelContext
        self.selectedDate = DateUtils.startOfDay(selectedDate)
        load()
    }

    func load() {
        loadHabits()
        loadFirstEntryDate()
        loadOrCreateDayEntry()
        updateTotal()
    }

    private func loadFirstEntryDate() {
        var descriptor = FetchDescriptor<DayEntry>(sortBy: [SortDescriptor(\.date, order: .forward)])
        descriptor.fetchLimit = 1
        firstEntryDate = (try? modelContext.fetch(descriptor).first).map { DateUtils.startOfDay($0.date) }
    }

    private func loadHabits() {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate<Habit> { $0.archivedAt == nil },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        habits = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func loadOrCreateDayEntry() {
        let dayStart = selectedDate
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: selectedDate) else { return }
        let descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate<DayEntry> { entry in
                entry.date >= dayStart && entry.date < dayEnd
            }
        )
        let existing = try? modelContext.fetch(descriptor).first
        if let existing = existing {
            dayEntry = existing
            return
        }
        let newEntry = DayEntry(date: selectedDate)
        modelContext.insert(newEntry)
        try? modelContext.save()
        dayEntry = newEntry
    }

    private func updateTotal() {
        guard let dayEntry = dayEntry else { totalPoints = 0; return }
        let versions = fetchAllHabitVersions()
        totalPoints = StatsEngine.pointsForDay(
            date: selectedDate,
            completedHabitIDs: dayEntry.completedHabitIDs,
            habitVersions: versions
        )
    }

    private func fetchAllHabitVersions() -> [HabitVersion] {
        (try? modelContext.fetch(FetchDescriptor<HabitVersion>())) ?? []
    }

    func toggleHabit(_ habit: Habit) {
        guard let entry = dayEntry else { return }
        var ids = entry.completedHabitIDs
        if ids.contains(habit.id) {
            ids.removeAll { $0 == habit.id }
        } else {
            ids.append(habit.id)
        }
        entry.completedHabitIDs = ids
        try? modelContext.save()
        updateTotal()
    }

    func isCompleted(_ habit: Habit) -> Bool {
        dayEntry?.completedHabitIDs.contains(habit.id) ?? false
    }

    /// True when the selected date is today (pinning only applies to today).
    var isViewingToday: Bool {
        DateUtils.isSameDay(selectedDate, Date())
    }

    func isPinned(_ habit: Habit) -> Bool {
        dayEntry?.pinnedHabitIDs.contains(habit.id) ?? false
    }

    func togglePin(_ habit: Habit) {
        guard isViewingToday, let entry = dayEntry else { return }
        var ids = entry.pinnedHabitIDs
        if ids.contains(habit.id) {
            ids.removeAll { $0 == habit.id }
        } else {
            ids.append(habit.id)
        }
        entry.pinnedHabitIDs = ids
        try? modelContext.save()
    }

    /// Habits pinned for today, sorted by point value (descending).
    var pinnedHabits: [Habit] {
        guard let entry = dayEntry else { return [] }
        let pinnedIds = Set(entry.pinnedHabitIDs)
        return habits
            .filter { pinnedIds.contains($0.id) }
            .sorted { pointValue(for: $0) > pointValue(for: $1) }
    }

    /// Habits not pinned for today, sorted by point value (descending).
    var unpinnedHabits: [Habit] {
        guard let entry = dayEntry else { return habitsSortedByPointValue }
        let pinnedIds = Set(entry.pinnedHabitIDs)
        return habits
            .filter { !pinnedIds.contains($0.id) }
            .sorted { pointValue(for: $0) > pointValue(for: $1) }
    }

    /// All habits sorted by point value (descending). Use for past days when pinning is not shown.
    var habitsSortedByPointValue: [Habit] {
        habits.sorted { pointValue(for: $0) > pointValue(for: $1) }
    }

    /// Single list for display: when viewing today, pinned first (by point value) then unpinned (by point value); otherwise all habits by point value.
    var displayHabits: [Habit] {
        if isViewingToday {
            return pinnedHabits + unpinnedHabits
        }
        return habitsSortedByPointValue
    }

    /// Point value for this habit on the selected date (from the valid HabitVersion).
    func pointValue(for habit: Habit) -> Int {
        let dayStart = selectedDate
        let versions = fetchAllHabitVersions()
            .filter { $0.habitId == habit.id && $0.validFrom <= dayStart && ($0.validTo == nil || $0.validTo! >= dayStart) }
        return versions.max(by: { $0.validFrom < $1.validFrom })?.pointValue ?? 0
    }

    /// Switch to another day within [firstEntryDate, today]. Earlier or future dates are clamped.
    func selectDate(_ date: Date) {
        let normalized = DateUtils.startOfDay(date)
        let today = DateUtils.today
        let oldest = firstEntryDate ?? today
        selectedDate = min(max(normalized, oldest), today)
        load()
    }

    /// True when the selected date is before today (user can step forward one day).
    var canGoToNextDay: Bool {
        selectedDate < DateUtils.today
    }

    func previousDay() {
        guard let previous = calendar.date(byAdding: .day, value: -1, to: selectedDate) else { return }
        selectDate(previous)
    }

    func nextDay() {
        guard canGoToNextDay, let next = calendar.date(byAdding: .day, value: 1, to: selectedDate) else { return }
        selectDate(next)
    }

    /// Points earned on a given day (for day strip display). Does not create a DayEntry.
    func points(for date: Date) -> Int {
        let dayStart = DateUtils.startOfDay(date)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return 0 }
        let descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate<DayEntry> { entry in
                entry.date >= dayStart && entry.date < dayEnd
            }
        )
        let entry = try? modelContext.fetch(descriptor).first
        let completedIDs = entry?.completedHabitIDs ?? []
        let versions = fetchAllHabitVersions()
        return StatsEngine.pointsForDay(
            date: dayStart,
            completedHabitIDs: completedIDs,
            habitVersions: versions
        )
    }
}
