import Foundation
import SwiftData

@Model
final class DayEntry {
    @Attribute(.unique)
    var id: UUID
    @Attribute(.unique)
    var date: Date

    init(id: UUID = UUID(), date: Date) {
        self.id = id
        self.date = DateUtils.startOfDay(date)
    }
}
