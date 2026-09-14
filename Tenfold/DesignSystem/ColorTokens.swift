import SwiftUI

// MARK: - Foundation Tokens

// extension Color {
//     static let baseBackground = Color("BaseBackground")
//     static let baseSurface = Color("BaseSurface")
//     static let baseCanvas = Color("BaseCanvas")

//     static let baseText = Color("BaseText")

//     static let basePrimary = Color("BasePrimary")
//     static let baseSecondary = Color("BaseSecondary")
//     static let baseTertiary = Color("BaseTertiary")

//     static let baseSuccess = Color("BaseSuccess")
// }

// MARK: - Semantic Role Tokens

extension Color {
    // Surfaces
    static let background = Color("BaseBackground")
    static let surface = Color("BaseSurface")
    static let canvas = Color("BaseCanvas")

    // Text hierarchy
    static let textPrimary = Color("BaseText")
    static let textSecondary = Color("BaseText").opacity(0.7)
    static let textTertiary = Color("BaseText").opacity(0.45)

    // Accents
    static let primary = Color("BasePrimary")
    static let secondary = Color("BaseSecondary")
    static let tertiary = Color("BaseTertiary")

    /// Status
    static let success = Color("BaseSuccess")

    /// Utility
    static let divider = Color("BaseText").opacity(0.12)

    // progress
    static let progress0 = Color("BaseCanvas")
    static let progress1 = Color.mix(.baseCanvas, .baseTertiary, ratio: 0.20)
    static let progress2 = Color.mix(.baseCanvas, .baseTertiary, ratio: 0.40)
    static let progress3 = Color.mix(.baseCanvas, .baseTertiary, ratio: 0.60)
    static let progress4 = Color.mix(.baseCanvas, .baseTertiary, ratio: 0.80)
    static let progress5 = Color("BaseTertiary")
    static let progress6 = Color.mix(.baseTertiary, .baseSuccess, ratio: 0.20)
    static let progress7 = Color.mix(.baseTertiary, .baseSuccess, ratio: 0.40)
    static let progress8 = Color.mix(.baseTertiary, .baseSuccess, ratio: 0.60)
    static let progress9 = Color.mix(.baseTertiary, .baseSuccess, ratio: 0.80)
    static let progress10 = Color("BaseSuccess")
    static let progress11 = Color.mix(.baseSuccess, .basePrimary, ratio: 0.20)
    static let progress12 = Color.mix(.baseSuccess, .basePrimary, ratio: 0.40)
    static let progress13 = Color.mix(.baseSuccess, .basePrimary, ratio: 0.60)
    static let progress14 = Color.mix(.baseSuccess, .basePrimary, ratio: 0.80)
    static let progress15 = Color("BasePrimary")
    static let progress16 = Color.mix(.basePrimary, .baseSecondary, ratio: 0.20)
    static let progress17 = Color.mix(.basePrimary, .baseSecondary, ratio: 0.40)
    static let progress18 = Color.mix(.basePrimary, .baseSecondary, ratio: 0.60)
    static let progress19 = Color.mix(.basePrimary, .baseSecondary, ratio: 0.80)
    static let progress20 = Color("BaseSecondary")
}
