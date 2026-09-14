import Charts
import SwiftData
import SwiftUI

struct StatsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: StatsViewModel?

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
                viewModel = StatsViewModel(modelContext: modelContext)
            } else {
                viewModel?.load()
            }
        }
    }

    private func content(viewModel: StatsViewModel) -> some View {
        List {
            Section("Totals") {
                LabeledContent("Running total", value: "\(viewModel.runningTotal)")
                LabeledContent("All-time daily average", value: String(format: "%.1f", viewModel.dailyAverage))
                LabeledContent("Weekly average", value: String(format: "%.1f", viewModel.weeklyAverage))
            }
            Section("Pace") {
                VStack(alignment: .leading, spacing: 8) {
                    Text(paceText(viewModel.paceDelta))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    paceDeltaChart(viewModel: viewModel)
                }
            }
            Section("All-Time Average over time") {
                allTimeAverageChart(viewModel: viewModel)
            }
            Section("Weekly average over time") {
                weeklyAverageChart(viewModel: viewModel)
            }
            Section("Activity") {
                HeatmapView(grid: viewModel.heatmapGrid)
            }
        }
        .navigationTitle("Stats")
    }

    private func paceDeltaChart(viewModel: StatsViewModel) -> some View {
        let series = viewModel.paceDeltaSeries
        return Group {
            if series.isEmpty {
                Text("Need at least one day of data to show pace over time.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else {
                Chart {
                    RuleMark(y: .value("On pace", 0))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(.secondary)
                    ForEach(series, id: \.date) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Pace delta", point.paceDelta)
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).year(.twoDigits))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .chartYScale(domain: .automatic(includesZero: true))
                .frame(height: 200)
            }
        }
    }

    private func allTimeAverageChart(viewModel: StatsViewModel) -> some View {
        let series = viewModel.allTimeAverageSeries
        return Group {
            if series.isEmpty {
                Text("Need at least one day of data to show all-time average over time.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else {
                Chart {
                    RuleMark(y: .value("Target", 10))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(.secondary)
                    ForEach(series, id: \.date) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Avg points/day", point.dailyAverage)
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).year(.twoDigits))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .chartYScale(domain: .automatic(includesZero: true))
                .frame(height: 200)
            }
        }
    }

    private func weeklyAverageChart(viewModel: StatsViewModel) -> some View {
        let series = viewModel.weeklyAverageSeries
        return Group {
            if series.isEmpty {
                Text("Need at least 7 days of data to show weekly average.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else {
                Chart(series, id: \.date) { point in
                    LineMark(
                        x: .value("Week ending", point.date),
                        y: .value("Avg points/day", point.weeklyAverage)
                    )
                    .interpolationMethod(.catmullRom)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).year(.twoDigits))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .frame(height: 200)
            }
        }
    }

    private func paceText(_ delta: Int) -> String {
        if delta > 0 {
            return "+\(delta) points ahead of pace"
        } else if delta < 0 {
            return "\(-delta) points behind pace"
        } else {
            return "On pace"
        }
    }
}
