import SwiftData
import SwiftUI

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            NavigationStack {
                DayView()
                    .ignoresSafeArea(edges: .bottom)
            }
            .tabItem {
                Label("Day", systemImage: "checkmark.circle")
            }
            NavigationStack {
                StatsView()
            }
            .tabItem {
                Label("Stats", systemImage: "chart.bar")
            }
            NavigationStack {
                HabitsView()
            }
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
        }
        .background(Color.background)
        .task {
            try? SeedService.seedIfNeeded(context: modelContext)
        }
    }
}
