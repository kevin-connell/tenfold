import SwiftUI
import UIKit

// MARK: - Color Mixing

extension Color {
    static func mix(
        _ color1: Color,
        _ color2: Color,
        ratio: CGFloat
    ) -> Color {
        let ui1 = UIColor(color1)
        let ui2 = UIColor(color2)

        var r1: CGFloat = 0
        var g1: CGFloat = 0
        var b1: CGFloat = 0
        var a1: CGFloat = 0

        var r2: CGFloat = 0
        var g2: CGFloat = 0
        var b2: CGFloat = 0
        var a2: CGFloat = 0

        ui1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        ui2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)

        return Color(
            red: r1 * (1 - ratio) + r2 * ratio,
            green: g1 * (1 - ratio) + g2 * ratio,
            blue: b1 * (1 - ratio) + b2 * ratio
        )
    }
}

// MARK: - Progress Color

extension Color {
    static var progress: Color {
        Color.mix(.success, .primary, ratio: 0.5)
    }

    static func progressColor(_ progress: Double) -> Color {
        Color.mix(.secondary, .success, ratio: progress)
    }
}
