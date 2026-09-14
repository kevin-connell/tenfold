# SwiftUI Design System — Modern Token Palette

This document defines the **Modern Token Structure** used for colors in the app.
The goal is to maintain a **small, consistent palette** while enabling semantic UI roles and flexible theming.

The system follows this hierarchy:

```
Foundation Tokens (hex values)
        ↓
Role Tokens (semantic meaning)
        ↓
UI Components
```

This pattern is used in modern products like **Notion, Linear, and Apple apps**.

---

# 1. File Structure

Recommended project structure:

```
/DesignSystem
    ColorTokens.swift
    ColorMixing.swift
    Theme.swift
/Docs
    DesignSystem.md
/Assets.xcassets
    Colors
        BaseBackground
        BaseSurface
        BaseText
        BaseCanvas
        BasePrimary
        BaseSecondary
        BaseTertiary
        BaseSuccess
```

Colors are defined in **Assets.xcassets** with **light and dark variants**.

---

# 2. Foundation Tokens

Foundation tokens are the **only colors defined as hex values**.

These represent the **core palette of the application**.

| Token          | Purpose                     |
| -------------- | --------------------------- |
| BaseBackground | Main app background         |
| BaseSurface    | Cards / panels              |
| BaseCanvas     | Alternate background layer  |
| BaseText       | Primary readable text       |
| BasePrimary    | Brand color                 |
| BaseSecondary  | Secondary accent            |
| BaseTertiary   | Subtle accent / highlight   |
| BaseSuccess    | Completion / positive state |

Example palette:

### Light Mode

```
BaseBackground   #F7F7F8
BaseSurface      #FFFFFF
BaseCanvas       #F1F1F3
BaseText         #111111
BasePrimary      #5B7CFF
BaseSecondary    #8B8CF6
BaseTertiary     #B8C0FF
BaseSuccess      #3ECF8E
```

### Dark Mode

```
BaseBackground   #1C1C1E
BaseSurface      #2C2C2E
BaseCanvas       #242426
BaseText         #FFFFFF
BasePrimary      #6D8DFF
BaseSecondary    #9FA1FF
BaseTertiary     #C3C9FF
BaseSuccess      #47D79A
```

---

# 3. ColorTokens.swift

This file exposes **foundation tokens** to SwiftUI.

```swift
import SwiftUI

extension Color {

    static let baseBackground = Color("BaseBackground")
    static let baseSurface = Color("BaseSurface")
    static let baseCanvas = Color("BaseCanvas")

    static let baseText = Color("BaseText")

    static let basePrimary = Color("BasePrimary")
    static let baseSecondary = Color("BaseSecondary")
    static let baseTertiary = Color("BaseTertiary")

    static let baseSuccess = Color("BaseSuccess")
}
```

---

# 4. Semantic Role Tokens

These define **how colors are used in the UI**.

They allow the palette to evolve without rewriting UI code.

Example roles:

```swift
extension Color {

    // surfaces
    static let background = Color.baseBackground
    static let surface = Color.baseSurface
    static let canvas = Color.baseCanvas

    // text hierarchy
    static let textPrimary = Color.baseText
    static let textSecondary = Color.baseText.opacity(0.7)
    static let textTertiary = Color.baseText.opacity(0.45)

    // accents
    static let primary = Color.basePrimary
    static let secondary = Color.baseSecondary
    static let tertiary = Color.baseTertiary

    // status
    static let success = Color.baseSuccess

    // utility
    static let divider = Color.baseText.opacity(0.12)
}
```

---

# 5. Surface Hierarchy

Surface layers establish UI depth.

```
Background
   ↓
Canvas
   ↓
Surface
```

Typical usage:

```
App screen → background
Grouped content → canvas
Cards / panels → surface
```

---

# 6. Text Hierarchy

All text derives from **BaseText**.

```
Primary text → BaseText
Secondary text → BaseText 70%
Tertiary text → BaseText 45%
```

This ensures **consistent readability** across the UI.

---

# 7. Color Mixing

Sometimes UI states require a color **between two tokens**.

Example:
Progress halfway between **Success** and **Warning**.

Since asset catalogs cannot mix colors, this must be done in code.

---

## ColorMixing.swift

```swift
import SwiftUI
import UIKit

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
```

---

# 8. Example Mixed Token

Example progress color halfway between success and primary:

```swift
extension Color {

    static var progress: Color {
        Color.mix(.success, .primary, ratio: 0.5)
    }
}
```

---

# 9. Using Color Mixing for Progress

You can create **dynamic progress colors**.

Example:

```swift
func progressColor(_ progress: Double) -> Color {
    Color.mix(.secondary, .success, ratio: progress)
}
```

Usage:

```
0.0 progress → Secondary
0.5 progress → blended midpoint
1.0 progress → Success
```

Example UI:

```swift
ProgressView(value: progress)
    .tint(progressColor(progress))
```

This creates **smooth color transitions**.

---

# 10. Guidelines

### Use foundation tokens when

- defining new semantic roles
- designing new UI layers

### Use role tokens when

- styling UI components
- building views

### Use color mixing when

- representing gradients
- visualizing progress
- animating transitions

Avoid overusing mixing for **core UI colors**.

---

# 11. Best Practices

Keep the palette **small and stable**.

Target:

```
Foundation tokens: 8
Semantic tokens: 12–16
```

Benefits:

- easier dark mode support
- consistent UI hierarchy
- easier redesign later

---

# 12. Example Usage

```swift
struct HabitCard: View {

    var body: some View {

        VStack(alignment: .leading) {

            Text("Meditation")
                .foregroundStyle(.textPrimary)

            Text("5 day streak")
                .foregroundStyle(.textSecondary)

        }
        .padding()
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
```

---

# Summary

The Modern Token Palette provides:

- minimal base colors
- semantic UI roles
- consistent hierarchy
- flexible color mixing
- easy dark mode support

This approach keeps the design system **simple, scalable, and maintainable**.
