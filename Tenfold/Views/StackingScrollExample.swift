import SwiftUI

struct StackingScrollExample: View {
  var body: some View {
    ScrollView {
      VStack(spacing: 16) {
        ForEach(0 ..< 20) { index in
          Card(index: index)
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
}

struct Card: View {
  let index: Int

  var body: some View {
    RoundedRectangle(cornerRadius: 16)
      .fill(.white)
      .frame(height: 60)
      .overlay(Text("Card \(index)").foregroundColor(.blue))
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
        // .blur(radius: (1 - opacity) * 3)
      }
      .zIndex(Double(index))
      .padding(.horizontal)
  }
}
