import Foundation
import SwiftData

@Observable
final class DayViewModel {
    var habits: [Habit] = []
    var dayEntry: DayEntry?
    var selectedDate: Date
    var totalPoints = 0
    var firstEntryDate: Date?

    private var dailyRecords: [DailyHabitRecord] = []
    private var revisions: [HabitRevision] = []
    private let modelContext: ModelContext
    private let calendar: Calendar

    init(
        modelContext: ModelContext,
        selectedDate: Date = Date(),
        calendar: Calendar = .current
    ) {
        self.modelContext = modelContext
        self.selectedDate = calendar.startOfDay(for: selectedDate)
        self.calendar = calendar
        load()
    }

    func load() {
        loadHabitsAndRevisions()
        loadFirstEntryDate()
        loadOrCreateDayEntry()
        loadDailyRecords()
        updateTotal()
    }

    private func loadHabitsAndRevisions() {
        habits = modelContext.fetchReporting(
            FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.createdAt)])
        )
        revisions = modelContext.fetchReporting(
            FetchDescriptor<HabitRevision>(sortBy: [SortDescriptor(\.effectiveFrom)])
        )
    }

    private func loadFirstEntryDate() {
        var descriptor = FetchDescriptor<DayEntry>(sortBy: [SortDescriptor(\.date, order: .forward)])
        descriptor.fetchLimit = 1
        firstEntryDate = modelContext.fetchReporting(descriptor).first.map { DateUtils.startOfDay($0.date) }
    }

    private func loadOrCreateDayEntry() {
        let dayStart = selectedDate
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return }
        let descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate<DayEntry> { $0.date >= dayStart && $0.date < dayEnd }
        )
        if let existing = modelContext.fetchReporting(descriptor).first {
            dayEntry = existing
            return
        }

        let entry = DayEntry(date: dayStart)
        modelContext.insert(entry)
        modelContext.saveReporting()
        dayEntry = entry
        firstEntryDate = min(firstEntryDate ?? dayStart, dayStart)
    }

    private func loadDailyRecords() {
        guard let entryId = dayEntry?.id else {
            dailyRecords = []
            return
        }
        let descriptor = FetchDescriptor<DailyHabitRecord>(
            predicate: #Predicate<DailyHabitRecord> { $0.dayEntryId == entryId }
        )
        dailyRecords = modelContext.fetchReporting(descriptor)
    }

    private func updateTotal() {
        totalPoints = StatsEngine.pointsForDay(
            date: selectedDate,
            completedHabitIDs: dailyRecords.filter(\.isCompleted).map(\.habitId),
            habitRevisions: revisions
        )
    }

    func toggleCompletion(_ habit: Habit) {
        let record = record(for: habit, creatingIfNeeded: true)
        record?.completedAt = record?.isCompleted == true ? nil : Date()
        removeIfEmpty(record)
        saveAndRefresh()
    }

    func isCompleted(_ habit: Habit) -> Bool {
        record(for: habit)?.isCompleted ?? false
    }

    var isViewingToday: Bool {
        DateUtils.isSameDay(selectedDate, Date())
    }

    func toggleIntention(_ habit: Habit) {
        guard isViewingToday else { return }
        let record = record(for: habit, creatingIfNeeded: true)
        record?.intendedAt = record?.isIntended == true ? nil : Date()
        removeIfEmpty(record)
        saveAndRefresh()
    }

    func isIntended(_ habit: Habit) -> Bool {
        record(for: habit)?.isIntended ?? false
    }

    var displayHabits: [Habit] {
        let recordedHabitIDs = Set(dailyRecords.map(\.habitId))
        let available = habits.filter {
            $0.wasAvailable(on: selectedDate) || recordedHabitIDs.contains($0.id)
        }

        return available.sorted { lhs, rhs in
            if isViewingToday, isIntended(lhs) != isIntended(rhs) {
                return isIntended(lhs)
            }
            let lhsPoints = pointValue(for: lhs)
            let rhsPoints = pointValue(for: rhs)
            if lhsPoints != rhsPoints { return lhsPoints > rhsPoints }
            return name(for: lhs).localizedCaseInsensitiveCompare(name(for: rhs)) == .orderedAscending
        }
    }

    func revision(for habit: Habit, on date: Date? = nil) -> HabitRevision? {
        let effectiveDay = DateUtils.startOfDay(date ?? selectedDate)
        return revisions
            .filter { $0.habitId == habit.id && DateUtils.startOfDay($0.effectiveFrom) <= effectiveDay }
            .max(by: { $0.effectiveFrom < $1.effectiveFrom })
    }

    func name(for habit: Habit) -> String {
        revision(for: habit)?.name ?? habit.name
    }

    func icon(for habit: Habit) -> String {
        revision(for: habit)?.icon ?? habit.icon
    }

    func pointValue(for habit: Habit) -> Int {
        revision(for: habit)?.pointValue ?? 0
    }

    func selectDate(_ date: Date) {
        let normalized = DateUtils.startOfDay(date)
        let today = DateUtils.today
        let oldest = firstEntryDate ?? today
        selectedDate = min(max(normalized, oldest), today)
        load()
    }

    var canGoToNextDay: Bool { selectedDate < DateUtils.today }

    func previousDay() {
        guard let previous = calendar.date(byAdding: .day, value: -1, to: selectedDate) else { return }
        selectDate(previous)
    }

    func nextDay() {
        guard canGoToNextDay,
              let next = calendar.date(byAdding: .day, value: 1, to: selectedDate)
        else { return }
        selectDate(next)
    }

    func points(for date: Date) -> Int {
        let dayStart = DateUtils.startOfDay(date)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return 0 }
        let descriptor = FetchDescriptor<DayEntry>(
            predicate: #Predicate<DayEntry> { $0.date >= dayStart && $0.date < dayEnd }
        )
        guard let entry = modelContext.fetchReporting(descriptor).first else { return 0 }
        let entryId = entry.id
        let recordDescriptor = FetchDescriptor<DailyHabitRecord>(
            predicate: #Predicate<DailyHabitRecord> { $0.dayEntryId == entryId }
        )
        let records = modelContext.fetchReporting(recordDescriptor)
        return StatsEngine.pointsForDay(
            date: dayStart,
            completedHabitIDs: records.filter(\.isCompleted).map(\.habitId),
            habitRevisions: revisions
        )
    }

    private func record(
        for habit: Habit,
        creatingIfNeeded: Bool = false
    ) -> DailyHabitRecord? {
        if let existing = dailyRecords.first(where: { $0.habitId == habit.id }) {
            return existing
        }
        guard creatingIfNeeded, let dayEntry else { return nil }
        let newRecord = DailyHabitRecord(dayEntryId: dayEntry.id, habitId: habit.id)
        modelContext.insert(newRecord)
        dailyRecords.append(newRecord)
        return newRecord
    }

    private func removeIfEmpty(_ record: DailyHabitRecord?) {
        guard let record, record.isEmpty else { return }
        modelContext.delete(record)
        dailyRecords.removeAll { $0.id == record.id }
    }

    private func saveAndRefresh() {
        modelContext.saveReporting()
        updateTotal()
    }
}
