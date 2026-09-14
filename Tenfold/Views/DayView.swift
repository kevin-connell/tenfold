import SwiftData
import SwiftUI

struct DayView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DayViewModel?
    @State private var showDatePicker = false
    @State private var dayStripScrollTrigger = 0
    @State private var suppressScrollTracking = false

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = DayViewModel(modelContext: modelContext)
            } else {
                viewModel?.load()
            }
        }
    }

    private func content(_ viewModel: DayViewModel) -> some View {
        VStack(spacing: 0) {
            DayStripView(
                viewModel: viewModel,
                scrollTrigger: $dayStripScrollTrigger,
                suppressTracking: $suppressScrollTracking,
                showDatePicker: { showDatePicker = true }
            )
            .padding(.top, 6)
            .padding(.bottom, 4)
            .zIndex(1)

            DayProgressRing(points: viewModel.totalPoints)
            habitList(viewModel)
        }
        .background(Color.background)
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showDatePicker) {
            datePicker(viewModel)
        }
    }

    private func habitList(_ viewModel: DayViewModel) -> some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(Array(viewModel.displayHabits.enumerated()), id: \.element.id) { index, habit in
                    DayHabitRow(habit: habit, viewModel: viewModel)
                        .visualEffect { content, proxy in
                            let frame = proxy.frame(in: .named("dayHabitScroll"))
                            let distanceAbove = abs(min(0, frame.minY))
                            let progress = min(1, distanceAbove / 300)
                            return content
                                .scaleEffect(1 - (0.5 * progress))
                                .offset(y: distanceAbove * 0.85)
                                .opacity(1 - progress)
                        }
                        .zIndex(Double(index))
                        .padding(.horizontal)
                }
                Color.clear.frame(height: 120)
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollClipDisabled(true)
        .coordinateSpace(name: "dayHabitScroll")
    }

    private func datePicker(_ viewModel: DayViewModel) -> some View {
        DatePicker(
            "Date",
            selection: Binding(
                get: { viewModel.selectedDate },
                set: { selectDate($0, with: viewModel) }
            ),
            in: (viewModel.firstEntryDate ?? Date()) ... Date(),
            displayedComponents: .date
        )
        .datePickerStyle(.graphical)
        .presentationDetents([.medium, .large])
    }

    private func selectDate(_ date: Date, with viewModel: DayViewModel) {
        suppressScrollTracking = true
        viewModel.selectDate(date)
        dayStripScrollTrigger += 1
    }
}

#Preview {
    DayView()
}
