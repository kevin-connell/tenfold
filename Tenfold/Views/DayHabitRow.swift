import SwiftUI

struct DayHabitRow: View {
    let habit: Habit
    let viewModel: DayViewModel

    private var isIntended: Bool { viewModel.isIntended(habit) }
    private var isCompleted: Bool { viewModel.isCompleted(habit) }

    var body: some View {
        HStack(spacing: 8) {
            completionButton
            intentionControl
        }
        .padding(.trailing, 8)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .leading) {
            if isIntended {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.orange.opacity(0.8))
                    .frame(width: 4)
                    .padding(.leading, 6)
                    .padding(.vertical, 10)
            }
        }
    }

    private var completionButton: some View {
        Button {
            viewModel.toggleCompletion(habit)
        } label: {
            HStack {
                Image(systemName: viewModel.icon(for: habit))
                    .foregroundStyle(Color.textTertiary)
                Text(viewModel.name(for: habit))
                Spacer()
                Text("\(viewModel.pointValue(for: habit))")
                    .foregroundStyle(Color.textSecondary)
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isCompleted ? Color.success : Color.textTertiary)
            }
            .contentShape(Rectangle())
            .padding(.leading, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(viewModel.name(for: habit)), \(isCompleted ? "completed" : "not completed")")
    }

    @ViewBuilder
    private var intentionControl: some View {
        if viewModel.isViewingToday {
            Button {
                viewModel.toggleIntention(habit)
            } label: {
                intentionLabel
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isIntended ? "Remove intention" : "Set intention")
        } else if isIntended {
            intentionLabel
        }
    }

    private var intentionLabel: some View {
        Text(isIntended ? "Intended" : "Intend")
            .font(.caption.weight(.semibold))
            .foregroundStyle(isIntended ? Color.orange : Color.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
    }
}
