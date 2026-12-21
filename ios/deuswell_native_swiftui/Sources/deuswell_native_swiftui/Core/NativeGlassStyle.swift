import SwiftUI

extension View {
  /// Applies real iOS 26+ Liquid Glass (`.glassEffect`) with a clean filled
  /// material fallback on iOS 15–25.
  @ViewBuilder
  func deusGlass<S: Shape>(
    in shape: S,
    tint: Color? = nil,
    interactive: Bool = true
  ) -> some View {
    if #available(iOS 26.0, *) {
      if let tint {
        if interactive {
          self.glassEffect(.regular.tint(tint).interactive(), in: shape)
        } else {
          self.glassEffect(.regular.tint(tint), in: shape)
        }
      } else {
        if interactive {
          self.glassEffect(.regular.interactive(), in: shape)
        } else {
          self.glassEffect(.regular, in: shape)
        }
      }
    } else {
      self
        .background(
          tint ?? Color(UIColor.secondarySystemGroupedBackground),
          in: shape
        )
        .overlay(
          shape.stroke(
            tint != nil ? Color.white.opacity(0.22) : Color.primary.opacity(0.10),
            lineWidth: 0.5
          )
        )
    }
  }
}
