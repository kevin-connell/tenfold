import SwiftUI
import SwiftData

struct HabitsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HabitsViewModel?
    @State private var showingAdd = false
    @State private var newHabitName = ""
    @State private var newHabitPoints = 1
    @State private var editingHabit: Habit?
    @State private var editName = ""
    @State private var editPoints = 0

    var body: some View {
        Group {
            if let viewModel = viewModel {
                content(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = HabitsViewModel(modelContext: modelContext)
            } else {
                viewModel?.load()
            }
        }
        .sheet(isPresented: $showingAdd) {
            addSheet(viewModel: viewModel)
        }
        .sheet(item: $editingHabit) { habit in
            if let vm = viewModel {
                editSheet(habit: habit, viewModel: vm)
            }
        }
    }

    private func content(viewModel: HabitsViewModel) -> some View {
        List {
            ForEach(viewModel.habits, id: \.id) { habit in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.name)
                        Text("\(viewModel.currentPointValue(for: habit)) pts")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if !habit.isArchived {
                        Button("Edit") {
                            editName = habit.name
                            editPoints = viewModel.currentPointValue(for: habit)
                            editingHabit = habit
                        }
                        Button("Archive", role: .destructive) {
                            viewModel.archive(habit)
                        }
                    }
                }
                .onTapGesture {
                    guard !habit.isArchived else { return }
                    editName = habit.name
                    editPoints = viewModel.currentPointValue(for: habit)
                    editingHabit = habit
                }
            }
        }
        .navigationTitle("Habits")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add") {
                    newHabitName = ""
                    newHabitPoints = 1
                    showingAdd = true
                }
            }
        }
    }

    private func addSheet(viewModel: HabitsViewModel?) -> some View {
        NavigationStack {
            Form {
                TextField("Name", text: $newHabitName)
                Stepper("Points: \(newHabitPoints)", value: $newHabitPoints, in: 1...10)
            }
            .navigationTitle("New Habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAdd = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let name = newHabitName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !name.isEmpty {
                            viewModel?.addHabit(name: name, pointValue: newHabitPoints)
                        }
                        showingAdd = false
                    }
                    .disabled(newHabitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func editSheet(habit: Habit, viewModel: HabitsViewModel) -> some View {
        NavigationStack {
            Form {
                TextField("Name", text: $editName)
                Stepper("Points: \(editPoints)", value: $editPoints, in: 0...20)
            }
            .navigationTitle("Edit Habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { editingHabit = nil }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let name = editName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !name.isEmpty {
                            viewModel.updateName(habit, to: name)
                        }
                        viewModel.setPointValue(habit, to: editPoints)
                        editingHabit = nil
                    }
                    .disabled(editName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

extension Habit: Identifiable {}
