import SwiftUI
import UIKit

// MARK: - SymbolGroup (grouped SF Symbol capsule / Liquid Glass toolbar)

final class NativeSymbolGroupModel: NativeViewModel {
  @Published var items: [NativeSymbolGroupItemModel] = []
  @Published var tint: Color?
  @Published var compact: Bool = false

  override func apply(params: [String: Any]) {
    items = NativeSerialization.symbolGroupItems(from: params["items"])
    tint = NativeSerialization.color(from: params["tint"])
    if let v = params["compact"] as? Bool { compact = v }
  }
}

struct NativeSymbolGroupSwiftUIView: View {
  @ObservedObject var model: NativeSymbolGroupModel

  var body: some View {
    HStack(spacing: model.compact ? 2 : 6) {
      ForEach(model.items) { item in
        Button(role: item.role == "destructive" ? .destructive : nil) {
          NativeHaptics.selection()
          model.emit("onTap", item.id)
        } label: {
          HStack(spacing: 4) {
            Image(systemName: item.systemImage)
              .font(.system(size: model.compact ? 16 : 18, weight: .medium))
            if let label = item.label, !label.isEmpty {
              Text(label)
                .font(.subheadline.weight(.medium))
            }
          }
          .foregroundColor(foregroundColor(for: item))
          .padding(.horizontal, model.compact ? 10 : 12)
          .padding(.vertical, model.compact ? 6 : 8)
          .background(
            item.selected
              ? (model.tint ?? Color.accentColor).opacity(0.18)
              : Color.clear
          )
          .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!item.enabled)
      }
    }
    .padding(4)
    .deusGlass(in: Capsule())
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func foregroundColor(for item: NativeSymbolGroupItemModel) -> Color {
    if item.role == "destructive" { return .red }
    if item.selected { return model.tint ?? .accentColor }
    return .primary
  }
}

// MARK: - ScrollNavigationView (Large Title + Searchable + Scroll Edge Effect)

final class NativeScrollNavigationModel: NativeViewModel {
  @Published var title: String = "Explore"
  @Published var searchPlaceholder: String = "Search"
  @Published var searchText: String = ""
  @Published var items: [NativeListItemModel] = []
  @Published var trailingActions: [NativeBarActionModel] = []
  @Published var scrollEdgeStyle: String = "soft"
  @Published var showSearchBar: Bool = true
  @Published var showBackButton: Bool = false
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["title"] as? String { title = v }
    if let v = params["searchPlaceholder"] as? String { searchPlaceholder = v }
    if let v = params["searchText"] as? String, v != searchText { searchText = v }
    items = NativeSerialization.listItems(from: params["items"])
    trailingActions = NativeSerialization.barActions(from: params["trailingActions"])
    if let v = params["scrollEdgeStyle"] as? String { scrollEdgeStyle = v }
    if let v = params["showSearchBar"] as? Bool { showSearchBar = v }
    if let v = params["showBackButton"] as? Bool { showBackButton = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeScrollNavigationSwiftUIView: View {
  @ObservedObject var model: NativeScrollNavigationModel

  private var filteredItems: [NativeListItemModel] {
    let query = model.searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard !query.isEmpty else { return model.items }
    return model.items.filter {
      $0.title.lowercased().contains(query) ||
      ($0.subtitle?.lowercased().contains(query) ?? false)
    }
  }

  var body: some View {
    let searchBinding = Binding<String>(
      get: { model.searchText },
      set: { newValue in
        if model.searchText != newValue {
          model.searchText = newValue
          model.emit("onSearchChanged", newValue)
        }
      }
    )

    if #available(iOS 16.0, *) {
      NavigationStack {
        listContent(searchBinding: searchBinding)
      }
      .tint(model.tint)
    } else {
      NavigationView {
        listContent(searchBinding: searchBinding)
      }
      .navigationViewStyle(.stack)
      .tint(model.tint)
    }
  }

  @ViewBuilder
  private func listContent(searchBinding: Binding<String>) -> some View {
    let baseList = List {
      Section {
        Text("Scroll down to collapse the Large Title, reveal the native search bar & see the iOS Scroll Edge Effect.")
          .font(.footnote)
          .foregroundColor(.secondary)
      }
      Section("Items (\(filteredItems.count))") {
        ForEach(filteredItems) { item in
          Button {
            model.emit("onItemTap", item.id)
          } label: {
            HStack(spacing: 12) {
              if let symbol = item.systemImage, !symbol.isEmpty {
                Image(systemName: symbol)
                  .font(.body.weight(.medium))
                  .foregroundColor(model.tint ?? .accentColor)
                  .frame(width: 26)
              }
              VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                  .foregroundColor(.primary)
                if let subtitle = item.subtitle, !subtitle.isEmpty {
                  Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
              }
              Spacer()
              if let trailing = item.trailingText, !trailing.isEmpty {
                Text(trailing)
                  .font(.caption)
                  .foregroundColor(.secondary)
              }
              if item.showDisclosure {
                Image(systemName: "chevron.right")
                  .font(.caption2.weight(.semibold))
                  .foregroundColor(Color(UIColor.tertiaryLabel))
              }
            }
          }
        }
      }
    }
    .listStyle(.insetGrouped)
    .navigationTitle(model.title)
    .navigationBarTitleDisplayMode(.large)
    .applyScrollEdge(style: model.scrollEdgeStyle)
    .toolbar {
      if model.showBackButton {
        ToolbarItem(placement: .navigationBarLeading) {
          Button {
            NativeHaptics.impact(.light)
            model.emit("onBack")
          } label: {
            Image(systemName: "chevron.left")
          }
        }
      }
      ToolbarItemGroup(placement: .navigationBarTrailing) {
        ForEach(model.trailingActions) { action in
          Button {
            model.emit("onToolbarAction", action.id)
          } label: {
            if let symbol = action.systemImage, !symbol.isEmpty {
              Image(systemName: symbol)
            } else {
              Text(action.title ?? "")
            }
          }
          .disabled(!action.enabled)
        }
      }
    }

    if model.showSearchBar {
      baseList.searchable(text: searchBinding, prompt: model.searchPlaceholder)
    } else {
      baseList
    }
  }
}

extension View {
  @ViewBuilder
  func applyScrollEdge(style: String) -> some View {
    if #available(iOS 26.0, *) {
      switch style {
      case "hard":
        self
          .scrollEdgeEffectStyle(.hard, for: .top)
          .scrollEdgeEffectStyle(.hard, for: .bottom)
      case "automatic":
        self
          .scrollEdgeEffectStyle(.automatic, for: .top)
          .scrollEdgeEffectStyle(.automatic, for: .bottom)
      default:
        // Use .soft adaptive wash matching iOS 26/27 native Scroll Edge Effect
        self
          .scrollEdgeEffectStyle(.soft, for: .top)
          .scrollEdgeEffectStyle(.soft, for: .bottom)
      }
    } else if #available(iOS 16.0, *) {
      self.toolbarBackground(.visible, for: .navigationBar)
    } else {
      self
    }
  }
}
