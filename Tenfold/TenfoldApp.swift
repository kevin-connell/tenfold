import SwiftData
import SwiftUI

@main
struct TenfoldApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Habit.self,
            HabitVersion.self,
            DayEntry.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.background)
        }
        .modelContainer(sharedModelContainer)
    }
}
