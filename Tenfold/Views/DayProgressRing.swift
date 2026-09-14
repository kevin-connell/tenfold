import SwiftUI

private struct RingShape: Shape {
    var percent: Double

    var animatableData: Double {
        get { percent }
        set { percent = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let endAngle = Angle(degrees: (percent / 100 * 360) - 90)
        return Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: endAngle,
                clockwise: false
            )
        }
    }
}

struct DayProgressRing: View {
    let points: Int

    private static let palette: [Color] = [
        .progress0, .progress1, .progress2, .progress3, .progress4,
        .progress5, .progress6, .progress7, .progress8, .progress9,
        .progress10, .progress11, .progress12, .progress13, .progress14,
        .progress15, .progress16, .progress17, .progress18, .progress19,
        .progress20
    ]

    private var progress: Double {
        Double(points) / Double(StatsEngine.dailyTarget)
    }

    var body: some View {
        ZStack {
            RingShape(percent: 100)
                .stroke(Color.canvas, style: StrokeStyle(lineWidth: 20))

            RingShape(percent: progress * 100)
                .stroke(
                    gradient,
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .animation(.easeInOut(duration: 0.35), value: progress)

            endpoint

            Text("\(points)")
                .font(.system(size: 56, weight: .semibold, design: .rounded))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.35), value: points)
        }
        .frame(width: 160, height: 160)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
    }

    private var endpoint: some View {
        Circle()
            .fill(lastColor)
            .frame(width: 20, height: 20)
            .offset(y: -80)
            .rotationEffect(.degrees(progress * 360))
            .animation(.easeInOut(duration: 0.35), value: progress)
    }

    private var gradient: AngularGradient {
        let endIndex = min(max(Int(progress * 10), 0), Self.palette.count - 1)
        let startIndex = max(endIndex - 10, 0)
        return AngularGradient(
            colors: Array(Self.palette[startIndex ... endIndex]),
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(-90 + progress * 360)
        )
    }

    private var lastColor: Color {
        guard progress > 0 else { return .clear }
        let index = min(max(Int(progress * 10), 0), Self.palette.count - 1)
        return Self.palette[index]
    }
}
