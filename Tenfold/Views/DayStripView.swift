import SwiftUI
import UIKit

private struct DayStripScrollTracker: ViewModifier {
    let dates: [Date]
    let itemStride: CGFloat
    let viewModel: DayViewModel
    let suppress: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.x
            } action: { _, offset in
                guard !suppress else { return }
                let index = max(0, min(Int((offset / itemStride).rounded()), dates.count - 1))
                let centeredDate = dates[index]
                if !DateUtils.isSameDay(centeredDate, viewModel.selectedDate) {
                    UISelectionFeedbackGenerator().selectionChanged()
                    viewModel.selectDate(centeredDate)
                }
            }
        } else {
            content
        }
    }
}

private struct CenterSnapBehavior: ScrollTargetBehavior {
    let itemStride: CGFloat

    func updateTarget(_ target: inout ScrollTarget, context _: TargetContext) {
        let index = (target.rect.minX / itemStride).rounded()
        target.rect.origin.x = max(0, index * itemStride)
    }
}

struct DayStripView: View {
    let viewModel: DayViewModel
    @Binding var scrollTrigger: Int
    @Binding var suppressTracking: Bool
    let showDatePicker: () -> Void

    private let itemWidth: CGFloat = 28
    private let itemSpacing: CGFloat = 8

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }()

    private var today: Date { DateUtils.today }
    private var itemStride: CGFloat { itemWidth + itemSpacing }

    private var dates: [Date] {
        let start = viewModel.firstEntryDate ?? today
        let count = max(1, DateUtils.totalDays(from: start, to: today))
        return (0 ..< count).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: start)
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                strip(proxy: proxy, width: geometry.size.width)
            }
        }
        .frame(height: 56)
        .frame(maxWidth: .infinity)
        .overlay {
            buttons
                .padding(.horizontal, 20)
        }
    }

    private func strip(proxy: ScrollViewProxy, width: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: itemSpacing) {
                ForEach(dates, id: \.timeIntervalSince1970) { date in
                    day(date)
                        .frame(width: itemWidth)
                        .id(date.timeIntervalSince1970)
                }
            }
            .padding(.horizontal, (width - itemWidth) / 2)
        }
        .scrollTargetBehavior(CenterSnapBehavior(itemStride: itemStride))
        .modifier(DayStripScrollTracker(
            dates: dates,
            itemStride: itemStride,
            viewModel: viewModel,
            suppress: suppressTracking
        ))
        .onAppear {
            proxy.scrollTo(today.timeIntervalSince1970, anchor: .center)
        }
        .onChange(of: scrollTrigger) { _, _ in
            proxy.scrollTo(viewModel.selectedDate.timeIntervalSince1970, anchor: .center)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                suppressTracking = false
            }
        }
    }

    private func day(_ date: Date) -> some View {
        let points = viewModel.points(for: date)
        let progress = Double(points) / Double(StatsEngine.dailyTarget)
        let hasPoints = progress > 0
        let isSelected = DateUtils.isSameDay(date, viewModel.selectedDate)

        return VStack(spacing: 2) {
            Text(isSelected
                ? Self.monthFormatter.string(from: date).uppercased()
                : Self.dayFormatter.string(from: date))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.secondary)
                .frame(height: 14)

            RoundedRectangle(cornerRadius: 6)
                .fill(hasPoints ? progressColor(progress) : Color.canvas)
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(isSelected ? Color.primary : Color.clear, lineWidth: 1.5)
                }
                .frame(width: itemWidth, height: 28)
                .overlay {
                    Text(isSelected ? Self.dayFormatter.string(from: date) : "\(points)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(hasPoints && !isSelected ? Color.surface : Color.textPrimary)
                }
        }
    }

    private var buttons: some View {
        HStack {
            styledButton(action: showDatePicker) {
                Image(systemName: "calendar")
            }
            Spacer()
            styledButton(action: selectToday) {
                Text("Today")
            }
        }
    }

    @ViewBuilder
    private func styledButton<Label: View>(
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) -> some View {
        if #available(iOS 26.0, *) {
            Button(action: action, label: label).buttonStyle(.glass)
        } else {
            Button(action: action, label: label).buttonStyle(.bordered)
        }
    }

    private func selectToday() {
        suppressTracking = true
        viewModel.selectDate(today)
        scrollTrigger += 1
    }

    private func progressColor(_ progress: Double) -> Color {
        let bounded = min(max(progress, 0), 2)
        return Color.progressColor(bounded / 2)
    }
}
