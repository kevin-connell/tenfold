import Foundation
import SwiftData

@Model
final class HabitVersion {
    var id: UUID
    var habitId: UUID
    var pointValue: Int
    var validFrom: Date
    var validTo: Date?

    init(
        id: UUID = UUID(),
        habitId: UUID,
        pointValue: Int,
        validFrom: Date,
        validTo: Date? = nil
    ) {
        self.id = id
        self.habitId = habitId
        self.pointValue = pointValue
        self.validFrom = validFrom
        self.validTo = validTo
    }

    func isValid(on date: Date) -> Bool {
        let day = DateUtils.startOfDay(date)
        let from = DateUtils.startOfDay(validFrom)
        if day < from { return false }
        guard let validTo = validTo else { return true }
        return day <= DateUtils.startOfDay(validTo)
    }
}
