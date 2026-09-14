import SwiftData
import SwiftUI
import UIKit

private extension Double {
    func toRadians() -> Double {
        self * .pi / 180
    }

    func toCGFloat() -> CGFloat {
        CGFloat(self)
    }
}

/// Ring shape: percent 0–100, startAngle -90 (top), animatable.
/// https://liquidcoder.com/swiftui-ring-animation/
private struct RingShape: Shape {
    static func percentToAngle(percent: Double, startAngle: Double) -> Double {
        (percent / 100 * 360) + startAngle
    }

    var percent: Double
    var startAngle: Double
    var drawnClockwise: Bool

    var animatableData: Double {
        get { percent }
        set { percent = newValue }
    }

    init(percent: Double = 100, startAngle: Double = -90, drawnClockwise: Bool = false) {
        self.percent = percent
        self.startAngle = startAngle
        self.drawnClockwise = drawnClockwise
    }

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let endAngle = Angle(degrees: RingShape.percentToAngle(percent: percent, startAngle: startAngle))
        return Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: Angle(degrees: startAngle),
                endAngle: endAngle,
                clockwise: drawnClockwise
            )
        }
    }
}

/// Fires during live scroll (iOS 18+) and updates the selected date as the center item changes.
private struct DayStripScrollTracker: ViewModifier {
    let dates: [Date]
    let itemStride: CGFloat
    let viewModel: DayViewModel
    let suppress: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .onScrollGeometryChange(for: CGFloat.self) { geo in
                    geo.contentOffset.x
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

struct DayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel: DayViewModel?
    @State private var showDatePicker = false
    /// Incremented to trigger a programmatic scroll to viewModel.selectedDate.
    @State private var dayStripScrollTrigger = 0
    /// True while a programmatic scroll animation is running, to suppress live scroll tracking.
    @State private var suppressScrollTracking = false

    private static var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }

    private static var weekdayLetterFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE"
        return formatter
    }

    private static var shortDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }

    private static var shortMonthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }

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
                viewModel = DayViewModel(modelContext: modelContext)
            } else {
                viewModel?.load()
            }
        }
    }

    private func content(viewModel: DayViewModel) -> some View {
        let dateBinding = Binding<Date>(
            get: { viewModel.selectedDate },
            set: {
                suppressScrollTracking = true
                viewModel.selectDate($0)
                dayStripScrollTrigger += 1
            }
        )
        return VStack(spacing: 0) {
            // Header: day strip with overlaid buttons, ring
            VStack(spacing: 0) {
                dayStrip(viewModel: viewModel)
                    .padding(.top, 6)
                    .padding(.bottom, 4)
                    .frame(maxWidth: .infinity)
                    .overlay {
                        dayStripButtons(viewModel: viewModel)
                            .padding(.horizontal, 20)
                    }
                ringGauge(points: viewModel.totalPoints)
                    .frame(maxWidth: .infinity)
                    .zIndex(Double.infinity)
            }
            .frame(maxWidth: .infinity)
            .zIndex(1)
            // .background(Color(red: 0.871, green: 0.965, blue: 0.961))

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(viewModel.displayHabits.enumerated()), id: \.element.id) { index, habit in
                        habitRow(habit, viewModel: viewModel)
                            .visualEffect { content, proxy in
                                let frame = proxy.frame(in: .named("scroll"))
                                let distanceAbove = abs(min(0, frame.minY))

                                let offsetY = distanceAbove * 0.85
                                let scale = 1 - (0.5 * min(1, distanceAbove / 300))
                                let opacity = 1 - min(1, distanceAbove / 300)

                                return content
                                    .scaleEffect(scale)
                                    .offset(y: offsetY)
                                    .opacity(opacity)
                            }
                            .zIndex(Double(index))
                            .padding(.horizontal)
                    }
                    Color.clear
                        .frame(height: 120)
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled(true)
            .coordinateSpace(name: "scroll")
        }
        .background(Color.background)
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showDatePicker) {
            DatePicker(
                "Date",
                selection: dateBinding,
                in: (viewModel.firstEntryDate ?? Date()) ... Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .presentationDetents([.medium, .large])
        }
    }

    private func habitRow(_ habit: Habit, viewModel: DayViewModel) -> some View {
        let isPinned = viewModel.isViewingToday && viewModel.isPinned(habit)
        return Button {
            viewModel.toggleHabit(habit)
        } label: {
            HStack {
                Image(systemName: habit.icon)
                    .foregroundStyle(Color.textTertiary)
                Text(habit.name)
                Spacer()
                Text("\(viewModel.pointValue(for: habit))")
                    .foregroundStyle(Color.textSecondary)
                Image(systemName: viewModel.isCompleted(habit) ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(viewModel.isCompleted(habit) ? Color(red: 0.2, green: 0.78, blue: 0.35) : Color.textTertiary)
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .background(
            Color.surface
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .leading) {
            if isPinned {
                RoundedRectangle(cornerRadius: 2)
                    .fill(
                        LinearGradient(
                            colors: [.orange.opacity(0.9), .orange.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 4)
                    .padding(.leading, 6)
                    .padding(.vertical, 10)
            }
        }
    }

    private static let ringGradientPalette: [Color] = [
        Color.progress0,
        Color.progress1,
        Color.progress2,
        Color.progress3,
        Color.progress4,
        Color.progress5,
        Color.progress6,
        Color.progress7,
        Color.progress8,
        Color.progress9,
        Color.progress10,
        Color.progress11,
        Color.progress12,
        Color.progress13,
        Color.progress14,
        Color.progress15,
        Color.progress16,
        Color.progress17,
        Color.progress18,
        Color.progress19,
        Color.progress20,
    ]

    private func gradient(for progress: Double) -> AngularGradient {
        let colors = Self.ringGradientPalette
        // Map progress (0...1+ fraction of target) to palette indices 0...10 (stops at 0, 0.25, ..., 2.5)
        let endIndex = min(Int(progress * 10), colors.count - 1)
        let startIndex = max(endIndex - 10, 0)
        let gradientColors = Array(colors[startIndex ... endIndex])

        return AngularGradient(
            gradient: Gradient(colors: gradientColors),
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(-90 + progress * 360)
        )
    }

    private static func lastGradientColor(for progress: Double) -> Color {
        if progress == 0 {
            return Color.white.opacity(0)
        }
        let colors = ringGradientPalette
        let endIndex = min(Int(progress * 10), colors.count - 1)

        return colors[endIndex]
    }

    private func ringGauge(points: Int) -> some View {
        let target = StatsEngine.dailyTarget
        let progress = target > 0 ? Double(points) / Double(target) : 0
        let percent = progress * 100

        let ringWidth: CGFloat = 20
        let size: CGFloat = 160
        let startAngle: Double = -90
        let radius = size / 2

        return ZStack {
            // Background ring (full circle)
            RingShape()
                .stroke(Color.canvas, style: StrokeStyle(lineWidth: ringWidth))

            // Foreground arc with round line cap (percent can exceed 100 for over-target)
            RingShape(percent: percent, startAngle: startAngle)
                .stroke(
                    gradient(for: progress),
                    style: StrokeStyle(lineWidth: ringWidth, lineCap: .round)
                )
                .animation(.easeInOut(duration: 0.35), value: progress)

            // End circle: sits at top of ring and rotates with progress so it follows the path
            Circle()
                .fill(Self.lastGradientColor(for: progress))
                .frame(width: ringWidth, height: ringWidth)
                .offset(y: -radius)
                .rotationEffect(.degrees(progress * 360))
                .animation(.easeInOut(duration: 0.35), value: progress)

            Text("\(points)")
                .font(.system(size: 56, weight: .semibold, design: .rounded))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.35), value: points)
        }
        .frame(width: size, height: size)
        .padding(.vertical, 24)
    }

    // private func dayStrip(viewModel: DayViewModel) -> some View {
    //     let calendar = Calendar.current
    //     let today = DateUtils.startOfDay(Date())
    //     let start: Date = viewModel.firstEntryDate ?? today
    //     let dayCount = max(1, DateUtils.totalDays(from: start, to: today))
    //     let dates: [Date] = (0 ..< dayCount).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    //     let todayId = today.timeIntervalSince1970
    //     return ScrollViewReader { proxy in
    //         ScrollView(.horizontal, showsIndicators: false) {
    //             LazyHStack(spacing: 8) {
    //                 ForEach(dates, id: \.timeIntervalSince1970) { date in
    //                     let points = viewModel.points(for: date)
    //                     let target = StatsEngine.dailyTarget
    //                     let progress = target > 0 ? Double(points) / Double(target) : 0
    //                     let gradientColor = Self.lastGradientColor(for: progress)
    //                     let hasPoints = progress > 0
    //                     let squareColor = hasPoints ? gradientColor : Color.canvas
    //                     let isSelected = DateUtils.isSameDay(date, viewModel.selectedDate)
    //                     Button {
    //                         viewModel.selectDate(date)
    //                     } label: {
    //                         VStack(spacing: 2) {
    //                             Text(Self.shortDateFormatter.string(from: date))
    //                                 .font(.system(size: 10, weight: .medium))
    //                                 .foregroundStyle(.secondary)
    //                             RoundedRectangle(cornerRadius: 6)
    //                                 .fill(squareColor)
    //                                 .overlay(
    //                                     RoundedRectangle(cornerRadius: 6)
    //                                         .strokeBorder(isSelected ? Color.primary : Color.clear, lineWidth: 1.5)
    //                                 )
    //                                 .frame(width: 28, height: 28)
    //                                 .overlay {
    //                                     Text("\(points)")
    //                                         .font(.system(size: 11, weight: .medium, design: .rounded))
    //                                         .foregroundStyle(hasPoints ? Color.surface : Color.textPrimary)
    //                                 }
    //                         }
    //                         .frame(width: 32)
    //                     }
    //                     .buttonStyle(.plain)
    //                     .id(date.timeIntervalSince1970)
    //                 }
    //             }
    //             .padding(.horizontal, 20)
    //         }
    //         .frame(height: 56)
    //         .onAppear {
    //             proxy.scrollTo(todayId, anchor: .trailing)
    //         }
    //         .onChange(of: viewModel.selectedDate) { _, _ in
    //             let selectedId = DateUtils.startOfDay(viewModel.selectedDate).timeIntervalSince1970
    //             proxy.scrollTo(selectedId, anchor: .center)
    //         }
    //     }
    // }

    private func dayStrip(viewModel: DayViewModel) -> some View {
        let calendar = Calendar.current
        let today = DateUtils.startOfDay(Date())
        let start: Date = viewModel.firstEntryDate ?? today
        let dayCount = max(1, DateUtils.totalDays(from: start, to: today))
        let dates: [Date] = (0 ..< dayCount).compactMap {
            calendar.date(byAdding: .day, value: $0, to: start)
        }

        let itemWidth: CGFloat = 28
        let itemSpacing: CGFloat = 8
        let itemStride = itemWidth + itemSpacing

        return GeometryReader { geometry in
            let horizontalPadding = (geometry.size.width - itemWidth) / 2
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: itemSpacing) {
                        ForEach(dates, id: \.timeIntervalSince1970) { date in
                            let points = viewModel.points(for: date)
                            let target = StatsEngine.dailyTarget
                            let progress = target > 0 ? Double(points) / Double(target) : 0
                            let gradientColor = Self.lastGradientColor(for: progress)
                            let hasPoints = progress > 0
                            let squareColor = hasPoints ? gradientColor : Color.canvas
                            let isSelected = DateUtils.isSameDay(date, viewModel.selectedDate)
                            let dayNumber = Self.shortDateFormatter.string(from: date)
                            let monthLabel = Self.shortMonthFormatter.string(from: date)

                            VStack(spacing: 2) {
                                ZStack {
                                    if !isSelected {
                                        Text(dayNumber)
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundStyle(Color.secondary)
                                    }
                                    if isSelected {
                                        Text(monthLabel.uppercased())
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundStyle(Color.secondary)
                                    }
                                }
                                .frame(height: 14)

                                RoundedRectangle(cornerRadius: 6)
                                    .fill(squareColor)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .strokeBorder(isSelected ? Color.primary : Color.clear, lineWidth: 1.5)
                                    )
                                    .frame(width: itemWidth, height: 28)
                                    .overlay {
                                        if isSelected {
                                            Text(dayNumber)
                                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                                .foregroundStyle(Color.textPrimary)
                                        } else {
                                            Text("\(points)")
                                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                                .foregroundStyle(hasPoints ? Color.surface : Color.textPrimary)
                                        }
                                    }
                            }
                            .frame(width: itemWidth)
                            .id(date.timeIntervalSince1970)
                        }
                    }
                    .padding(.horizontal, horizontalPadding)
                }
                .scrollTargetBehavior(CenterSnapBehavior(itemStride: itemStride))
                .modifier(DayStripScrollTracker(
                    dates: dates,
                    itemStride: itemStride,
                    viewModel: viewModel,
                    suppress: suppressScrollTracking
                ))
                .onAppear {
                    proxy.scrollTo(today.timeIntervalSince1970, anchor: .center)
                }
                // Programmatic scroll (date picker / Today button) — suppressed during animation
                // to avoid triggering haptics for every intermediate date.
                .onChange(of: dayStripScrollTrigger) { _, _ in
                    let normalized = DateUtils.startOfDay(viewModel.selectedDate)
                    proxy.scrollTo(normalized.timeIntervalSince1970, anchor: .center)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        suppressScrollTracking = false
                    }
                }
            }
        }
        .frame(height: 56)
    }

    private func dayStripButtons(viewModel: DayViewModel) -> some View {
        HStack {
            if #available(iOS 26.0, *) {
                Button {
                    showDatePicker = true
                } label: {
                    Image(systemName: "calendar")
                }
                .buttonStyle(.glass)
                Spacer()
                Button("Today") {
                    suppressScrollTracking = true
                    viewModel.selectDate(Date())
                    dayStripScrollTrigger += 1
                }
                .buttonStyle(.glass)
            } else {
                Button {
                    showDatePicker = true
                } label: {
                    Image(systemName: "calendar")
                }
                .buttonStyle(.bordered)
                Spacer()
                Button("Today") {
                    suppressScrollTracking = true
                    viewModel.selectDate(Date())
                    dayStripScrollTrigger += 1
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func dateRow(viewModel: DayViewModel) -> some View {
        HStack {
            if #available(iOS 26.0, *) {
                Button {
                    viewModel.previousDay()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.glass)
                Spacer()
                Button {
                    showDatePicker = true
                } label: {
                    Text(Self.dateFormatter.string(from: viewModel.selectedDate))
                        .font(.headline)
                }
                .buttonStyle(.glass)
                Spacer()
                Button {
                    viewModel.nextDay()
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.glass)
                .disabled(!viewModel.canGoToNextDay)
            } else {
                Button {
                    viewModel.previousDay()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.bordered)
                Spacer()
                Button {
                    showDatePicker = true
                } label: {
                    Text(Self.dateFormatter.string(from: viewModel.selectedDate))
                        .font(.headline)
                }
                .buttonStyle(.bordered)
                Spacer()
                Button {
                    viewModel.nextDay()
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.canGoToNextDay)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DayView() // Returns an instance of the view to display.
}
