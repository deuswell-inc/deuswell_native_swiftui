import SwiftUI
import UIKit

// MARK: - Liquid Glass Toast / Snackbar

final class DeusToastModel: NativeViewModel {
  @Published var message: String = ""
  @Published var systemImage: String?
  @Published var style: String = "info"
  @Published var position: String = "top"
  @Published var actionLabel: String?
  @Published var tint: Color?
  @Published var gradientColors: [Color] = []

  override func apply(params: [String: Any]) {
    if let v = params["message"] as? String { message = v }
    systemImage = params["systemImage"] as? String
    if let v = params["style"] as? String { style = v }
    if let v = params["position"] as? String { position = v }
    actionLabel = params["actionLabel"] as? String
    tint = NativeSerialization.color(from: params["tint"])
    if let rawColors = params["gradientColors"] as? [Any] {
      gradientColors = rawColors.compactMap { NativeSerialization.color(from: $0) }
    } else {
      gradientColors = []
    }
  }

  var hasGradient: Bool {
    gradientColors.count >= 2
  }

  var resolvedSymbol: String {
    if let s = systemImage, !s.isEmpty { return s }
    switch style {
    case "success": return "checkmark.circle.fill"
    case "warning": return "exclamationmark.triangle.fill"
    case "error": return "xmark.octagon.fill"
    default: return "info.circle.fill"
    }
  }

  var accent: Color {
    if let tint { return tint }
    switch style {
    case "success": return .green
    case "warning": return .orange
    case "error": return .red
    default: return .accentColor
    }
  }
}

struct DeusToastSwiftUIView: View {
  @ObservedObject var model: DeusToastModel

  var body: some View {
    let isGradient = model.hasGradient
    let fgColor: Color = isGradient ? .white : .primary
    let iconColor: Color = isGradient ? .white : model.accent
    let actionBg: Color = isGradient ? Color.white.opacity(0.22) : model.accent.opacity(0.14)
    let actionFg: Color = isGradient ? .white : model.accent

    HStack(spacing: 12) {
      Image(systemName: model.resolvedSymbol)
        .font(.system(size: 20, weight: .semibold))
        .foregroundColor(iconColor)

      Text(model.message)
        .font(.system(size: 15, weight: .medium))
        .foregroundColor(fgColor)
        .lineLimit(2)
        .frame(maxWidth: .infinity, alignment: .leading)

      if let label = model.actionLabel, !label.isEmpty {
        Button {
          NativeHaptics.impact(.light)
          model.emit("onAction")
        } label: {
          Text(label)
            .font(.system(size: 14.5, weight: .semibold))
            .foregroundColor(actionFg)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(actionBg, in: Capsule())
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 18)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background {
      if isGradient {
        LinearGradient(
          colors: model.gradientColors,
          startPoint: .topLeading,
          endPoint: .bottomTrailing
        )
        .opacity(0.88)
        .clipShape(Capsule())
      }
    }
    .deusGlass(in: Capsule(), interactive: false)
    .padding(2)
    .contentShape(Capsule())
    .gesture(
      DragGesture(minimumDistance: 8)
        .onEnded { value in
          let shouldDismiss = model.position == "top"
            ? value.translation.height < -14
            : value.translation.height > 14
          if shouldDismiss {
            NativeHaptics.impact(.light)
            model.emit("onDismiss")
          }
        }
    )
    .onAppear {
      NativeHaptics.impact(.light)
    }
  }
}
