import SwiftUI
import UIKit

// MARK: - Liquid Glass Filter / Selection Chips

struct DeusChipItemModel: Identifiable, Equatable {
  let id: String
  let label: String
  let systemImage: String?
  let deletable: Bool
  let enabled: Bool
}

final class DeusChipGroupModel: NativeViewModel {
  @Published var items: [DeusChipItemModel] = []
  @Published var selectedIds: [String] = []
  @Published var multiSelect: Bool = false
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let raw = params["items"] as? [[String: Any]] {
      items = raw.compactMap { dict in
        guard let id = dict["id"] as? String,
              let label = dict["label"] as? String else { return nil }
        return DeusChipItemModel(
          id: id,
          label: label,
          systemImage: dict["systemImage"] as? String,
          deletable: dict["deletable"] as? Bool ?? false,
          enabled: dict["enabled"] as? Bool ?? true
        )
      }
    }
    if let ids = params["selectedIds"] as? [String] { selectedIds = ids }
    if let m = params["multiSelect"] as? Bool { multiSelect = m }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct DeusChipGroupSwiftUIView: View {
  @ObservedObject var model: DeusChipGroupModel

  var body: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 8) {
        ForEach(model.items) { item in
          let isSelected = model.selectedIds.contains(item.id)
          chipView(item, isSelected: isSelected)
        }
      }
      .padding(.horizontal, 4)
      .padding(.vertical, 6)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }

  private func chipView(_ item: DeusChipItemModel, isSelected: Bool) -> some View {
    let accent = model.tint ?? Color.accentColor
    return HStack(spacing: 6) {
      Button {
        toggleSelection(item.id)
      } label: {
        HStack(spacing: 5) {
          if let symbol = item.systemImage, !symbol.isEmpty {
            Image(systemName: symbol)
              .font(.system(size: 13, weight: .semibold))
          }
          Text(item.label)
            .font(.system(size: 13.5, weight: isSelected ? .semibold : .medium))
            .lineLimit(1)
        }
        .foregroundColor(isSelected ? .white : .primary)
        .padding(.vertical, 7)
        .contentShape(Capsule())
      }
      .buttonStyle(DeusChipButtonStyle())
      .disabled(!item.enabled)

      if item.deletable {
        Button {
          NativeHaptics.impact(.light)
          model.emit("onDelete", item.id)
        } label: {
          Image(systemName: "xmark.circle.fill")
            .font(.system(size: 13.5))
            .foregroundColor(isSelected ? .white.opacity(0.88) : .secondary)
            .padding(.vertical, 7)
            .contentShape(Circle())
        }
        .buttonStyle(DeusChipButtonStyle())
        .disabled(!item.enabled)
      }
    }
    .padding(.horizontal, 14)
    .frame(height: 36)
    .contentShape(Capsule())
    .clipShape(Capsule())
    .deusGlass(in: Capsule(), tint: isSelected ? accent : nil, interactive: item.enabled)
    .opacity(item.enabled ? 1.0 : 0.45)
    .animation(.spring(response: 0.28, dampingFraction: 0.8), value: isSelected)
  }

  private func toggleSelection(_ id: String) {
    NativeHaptics.selection()
    var next = model.selectedIds
    if model.multiSelect {
      if let idx = next.firstIndex(of: id) {
        next.remove(at: idx)
      } else {
        next.append(id)
      }
    } else {
      next = [id]
    }
    model.selectedIds = next
    model.emit("onSelectionChanged", next)
  }
}

private struct DeusChipButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
      .opacity(configuration.isPressed ? 0.88 : 1.0)
      .animation(.spring(response: 0.2, dampingFraction: 0.75), value: configuration.isPressed)
  }
}
