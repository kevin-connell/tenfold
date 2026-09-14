import Foundation

enum HabitIconCategory: String, CaseIterable, Identifiable {
  case movement
  case mind
  case health
  case life
  case relationships
  case creativity
  case general

  var id: String {
    rawValue
  }

  var displayName: String {
    switch self {
    case .general: return "General"
    case .movement: return "Movement"
    case .mind: return "Mind"
    case .health: return "Health"
    case .life: return "Life"
    case .relationships: return "Relationships"
    case .creativity: return "Creativity"
    }
  }
}
