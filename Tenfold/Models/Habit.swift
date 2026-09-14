import Foundation
import SwiftData

@Model
final class Habit {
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
}
