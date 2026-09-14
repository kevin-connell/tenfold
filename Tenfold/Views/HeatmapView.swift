import SwiftUI

/// Calendar heatmap using neutral progress tiers from no activity through activity above the daily reference.
struct HeatmapView: View {
    let grid: [[(date: Date, points: Int)?]]
    var cellSize: CGFloat = 14
    var spacing: CGFloat = 3

    private static let weekdayLetters = ["S", "M", "T", "W", "T", "F", "S"]
    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }()

    private var columnCount: Int {
        grid.first?.count ?? 0
    }

    private var startDate: Date? {
        grid.flatMap { $0.compactMap { $0?.date } }.min()
    }

    /// Sunday on or before startDate (matches grid column 0).
    private var weekStart: Date? {
        guard let start = startDate else { return nil }
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: start)
        return cal.date(byAdding: .day, value: -(weekday - 1), to: start)
    }

    /// Pairs (column index, month abbreviation) for the first column of each month in range.
    private var monthLabels: [(column: Int, text: String)] {
        guard let start = weekStart, columnCount > 0 else { return [] }
        let cal = Calendar.current
        guard let end = grid.flatMap({ $0.compactMap { $0?.date } }).max() else { return [] }
        var result: [(Int, String)] = []
        var comps = cal.dateComponents([.year, .month], from: start)
        comps.day = 1
        guard var cursor = cal.date(from: comps) else { return [] }
        while cursor <= end {
            let daysFromWeekStart = cal.dateComponents([.day], from: start, to: cursor).day ?? 0
            let col = max(0, daysFromWeekStart / 7)
            if col < columnCount {
                result.append((col, Self.monthFormatter.string(from: cursor)))
            }
            guard let next = cal.date(byAdding: .month, value: 1, to: cursor) else { break }
            cursor = next
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 0) {
                // Fixed weekday labels — always visible when scrolling
                VStack(alignment: .trailing, spacing: spacing) {
                    Color.clear.frame(width: 12, height: cellSize + 2)
                    weekdayLabelsColumn
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: spacing) {
                        monthLabelsRow
                        gridContent
                    }
                    .padding(4)
                }
            }
            legend
        }
    }

    private var monthLabelsRow: some View {
        let gridWidth = CGFloat(columnCount) * cellSize + CGFloat(max(0, columnCount - 1)) * spacing
        return ZStack(alignment: .leading) {
            ForEach(monthLabels, id: \.column) { pair in
                Text(pair.text)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: true, vertical: false)
                    .offset(x: CGFloat(pair.column) * (cellSize + spacing))
            }
        }
        .frame(width: gridWidth, height: cellSize + 2, alignment: .leading)
    }

    private var weekdayLabelsColumn: some View {
        VStack(spacing: spacing) {
            ForEach(0 ..< 7, id: \.self) { row in
                Text(Self.weekdayLetters[row])
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 12, height: cellSize, alignment: .center)
            }
        }
    }

    private var gridContent: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(0 ..< 7, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0 ..< columnCount, id: \.self) { col in
                        cellView(cell: row < grid.count && col < grid[row].count ? grid[row][col] : nil)
                    }
                }
            }
        }
    }

    private func cellView(cell: (date: Date, points: Int)?) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(colorForPoints(cell?.points ?? 0))
            .frame(width: cellSize, height: cellSize)
    }

    private func colorForPoints(_ points: Int) -> Color {
        switch StatsEngine.heatmapTier(for: points) {
        case 0: return HeatmapColors.tier0
        case 1: return HeatmapColors.tier1
        case 2: return HeatmapColors.tier2
        case 3: return HeatmapColors.tier3
        case 4: return HeatmapColors.tier4
        default: return HeatmapColors.tier5
        }
    }

    private var legend: some View {
        HStack(spacing: 8) {
            Text("Less")
                .font(.caption2)
                .foregroundStyle(.secondary)
            HStack(spacing: 3) {
                ForEach(0 ... 5, id: \.self) { tier in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(HeatmapColors.color(forTier: tier))
                        .frame(width: 12, height: 12)
                }
            }
            Text("More")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

enum HeatmapColors {
    /// 0 points → White / empty
    static var tier0: Color {
        Color(.systemBackground)
    }

    /// 1–4 → Light Yellow
    static var tier1: Color {
        Color(light: .init(0.95, 0.95, 0.7), dark: .init(0.6, 0.6, 0.25))
    }

    /// 5–7 → Yellow
    static var tier2: Color {
        Color(light: .init(0.9, 0.9, 0.4), dark: .init(0.7, 0.7, 0.2))
    }

    /// 8–9 → Yellow-Green
    static var tier3: Color {
        Color(light: .init(0.65, 0.85, 0.4), dark: .init(0.45, 0.7, 0.3))
    }

    /// 10–14 → Green
    static var tier4: Color {
        Color(light: .init(0.35, 0.75, 0.35), dark: .init(0.3, 0.65, 0.3))
    }

    /// 15+ → Blue-Green
    static var tier5: Color {
        Color(light: .init(0.2, 0.6, 0.55), dark: .init(0.25, 0.55, 0.5))
    }

    static func color(forTier tier: Int) -> Color {
        switch tier {
        case 0: return tier0
        case 1: return tier1
        case 2: return tier2
        case 3: return tier3
        case 4: return tier4
        default: return tier5
        }
    }
}

private struct RGBColorComponents {
    let red: Double
    let green: Double
    let blue: Double

    init(_ red: Double, _ green: Double, _ blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

private extension Color {
    init(light: RGBColorComponents, dark: RGBColorComponents) {
        self.init(
            UIColor { trait in
                let components = trait.userInterfaceStyle == .dark ? dark : light
                return UIColor(
                    red: components.red,
                    green: components.green,
                    blue: components.blue,
                    alpha: 1
                )
            }
        )
    }
}

#Preview {
    var grid: [[(date: Date, points: Int)?]] = (0 ..< 7).map { _ in (0 ..< 52).map { _ in nil } }
    let calendar = Calendar.current
    var date = calendar.date(byAdding: .day, value: -364, to: Date()) ?? Date()
    for col in 0 ..< 52 {
        for row in 0 ..< 7 {
            let points = (col + row) % 6
            grid[row][col] = (date: date, points: points * 3)
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
        }
    }
    return HeatmapView(grid: grid)
        .padding()
}
