import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique)
    var id: UUID
    var name: String
    var icon: String
    var createdAt: Date
    var archivedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        icon: String = "star.fill",
        createdAt: Date = Date(),
        archivedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.createdAt = createdAt
        self.archivedAt = archivedAt
    }

    var isArchived: Bool { archivedAt != nil }

    func wasAvailable(on date: Date) -> Bool {
        let day = DateUtils.startOfDay(date)
        let createdDay = DateUtils.startOfDay(createdAt)
        guard createdDay <= day else { return false }
        guard let archivedAt else { return true }
        return day < DateUtils.startOfDay(archivedAt)
    }
}
