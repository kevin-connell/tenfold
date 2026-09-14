import Foundation
import SwiftData

/// A habit's independent intention and completion state for one day.
@Model
final class DailyHabitRecord {
    @Attribute(.unique)
    var id: UUID
    @Attribute(.unique)
    var dayHabitKey: String
    var dayEntryId: UUID
    var habitId: UUID
    var intendedAt: Date?
    var completedAt: Date?

    init(
        id: UUID = UUID(),
        dayEntryId: UUID,
        habitId: UUID,
        intendedAt: Date? = nil,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.dayHabitKey = "\(dayEntryId.uuidString):\(habitId.uuidString)"
        self.dayEntryId = dayEntryId
        self.habitId = habitId
        self.intendedAt = intendedAt
        self.completedAt = completedAt
    }

    var isIntended: Bool { intendedAt != nil }
    var isCompleted: Bool { completedAt != nil }
    var isEmpty: Bool { intendedAt == nil && completedAt == nil }
}
