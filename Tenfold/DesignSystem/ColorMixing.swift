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

        var redOne: CGFloat = 0
        var greenOne: CGFloat = 0
        var blueOne: CGFloat = 0
        var alphaOne: CGFloat = 0

        var redTwo: CGFloat = 0
        var greenTwo: CGFloat = 0
        var blueTwo: CGFloat = 0
        var alphaTwo: CGFloat = 0

        ui1.getRed(&redOne, green: &greenOne, blue: &blueOne, alpha: &alphaOne)
        ui2.getRed(&redTwo, green: &greenTwo, blue: &blueTwo, alpha: &alphaTwo)

        return Color(
            red: redOne * (1 - ratio) + redTwo * ratio,
            green: greenOne * (1 - ratio) + greenTwo * ratio,
            blue: blueOne * (1 - ratio) + blueTwo * ratio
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
