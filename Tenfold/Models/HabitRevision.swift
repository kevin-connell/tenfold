import Foundation
import SwiftData

/// A snapshot of a habit's user-facing definition beginning on `effectiveFrom`.
/// Revisions use half-open day ranges: the latest revision whose effective day is
/// on or before the selected day wins.
@Model
final class HabitRevision {
    @Attribute(.unique)
    var id: UUID
    @Attribute(.unique)
    var habitDayKey: String
    var habitId: UUID
    var name: String
    var details: String
    var examples: [String]
    var icon: String
    var pointValue: Int
    var effectiveFrom: Date

    init(
        id: UUID = UUID(),
        habitId: UUID,
        name: String,
        details: String = "",
        examples: [String] = [],
        icon: String = "star.fill",
        pointValue: Int,
        effectiveFrom: Date
    ) {
        self.id = id
        let effectiveDay = DateUtils.startOfDay(effectiveFrom)
        self.habitDayKey = "\(habitId.uuidString):\(effectiveDay.timeIntervalSinceReferenceDate)"
        self.habitId = habitId
        self.name = name
        self.details = details
        self.examples = examples
        self.icon = icon
        self.pointValue = pointValue
        self.effectiveFrom = effectiveDay
    }

    func isEffective(on date: Date) -> Bool {
        DateUtils.startOfDay(effectiveFrom) <= DateUtils.startOfDay(date)
    }
}
