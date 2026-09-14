import Foundation
import SwiftData

@Model
final class DayEntry {
    var id: UUID
    var date: Date
    var completedHabitIDStrings: [String]
    var pinnedHabitIDStrings: [String] = []

    init(id: UUID = UUID(), date: Date, completedHabitIDs: [UUID] = [], pinnedHabitIDs: [UUID] = []) {
        self.id = id
        self.date = date
        self.completedHabitIDStrings = completedHabitIDs.map(\.uuidString)
        self.pinnedHabitIDStrings = pinnedHabitIDs.map(\.uuidString)
    }

    var completedHabitIDs: [UUID] {
        get {
            completedHabitIDStrings.compactMap { UUID(uuidString: $0) }
        }
        set {
            completedHabitIDStrings = newValue.map(\.uuidString)
        }
    }

    var pinnedHabitIDs: [UUID] {
        get {
            pinnedHabitIDStrings.compactMap { UUID(uuidString: $0) }
        }
        set {
            pinnedHabitIDStrings = newValue.map(\.uuidString)
        }
    }
}
