import SwiftUI
import UIKit

// MARK: - PopupMenu

final class NativePopupMenuModel: NativeViewModel {
  @Published var label: String = "Options"
  @Published var systemImage: String?
  @Published var items: [NativeMenuItemModel] = []
  @Published var enabled: Bool = true
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["label"] as? String { label = v }
    systemImage = params["systemImage"] as? String
    items = NativeSerialization.menuItems(from: params["items"])
    if let v = params["enabled"] as? Bool { enabled = v }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

// MARK: - Recursive Menu Item View (supports nested submenus)

private struct NativeMenuItemsContentView: View {
  let items: [NativeMenuItemModel]
  let onSelect: (String) -> Void

  var body: some View {
    ForEach(items) { item in
      if !item.children.isEmpty {
        Menu {
          ForEach(item.children) { child in
            if !child.children.isEmpty {
              Menu {
                ForEach(child.children) { leaf in
                  actionButton(leaf)
                }
              } label: {
                itemLabel(child)
              }
            } else {
              actionButton(child)
            }
          }
        } label: {
          itemLabel(item)
        }
        .disabled(!item.enabled)
      } else {
        actionButton(item)
      }
    }
  }

  @ViewBuilder
  private func itemLabel(_ item: NativeMenuItemModel) -> some View {
    if let symbol = item.systemImage, !symbol.isEmpty {
      Label(item.title, systemImage: symbol)
    } else {
      Text(item.title)
    }
  }

  private func actionButton(_ item: NativeMenuItemModel) -> some View {
    Button(role: item.role == "destructive" ? .destructive : nil) {
      onSelect(item.id)
    } label: {
      itemLabel(item)
    }
    .disabled(!item.enabled)
  }
}

struct NativePopupMenuSwiftUIView: View {
  @ObservedObject var model: NativePopupMenuModel

  var body: some View {
    Menu {
      NativeMenuItemsContentView(items: model.items) { id in
        model.emit("onSelected", id)
      }
    } label: {
      Group {
        if let symbol = model.systemImage, !symbol.isEmpty {
          Label(model.label, systemImage: symbol)
        } else {
          Text(model.label)
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 10)
      .deusGlass(in: Capsule())
    }
    .disabled(!model.enabled)
    .tint(model.tint)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - ContextMenu

final class NativeContextMenuModel: NativeViewModel {
  @Published var label: String = "Press & hold"
  @Published var subtitle: String?
  @Published var systemImage: String?
  @Published var items: [NativeMenuItemModel] = []
  @Published var enabled: Bool = true

  override func apply(params: [String: Any]) {
    if let v = params["label"] as? String { label = v }
    subtitle = params["subtitle"] as? String
    systemImage = params["systemImage"] as? String
    items = NativeSerialization.menuItems(from: params["items"])
    if let v = params["enabled"] as? Bool { enabled = v }
  }
}

struct NativeContextMenuSwiftUIView: View {
  @ObservedObject var model: NativeContextMenuModel

  var body: some View {
    HStack(spacing: 12) {
      if let symbol = model.systemImage, !symbol.isEmpty {
        Image(systemName: symbol)
          .font(.title3)
          .foregroundColor(.accentColor)
      }
      VStack(alignment: .leading, spacing: 2) {
        Text(model.label)
          .font(.body.weight(.medium))
        if let subtitle = model.subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(.caption)
            .foregroundColor(.secondary)
        }
      }
      Spacer()
      Image(systemName: "ellipsis.circle")
        .foregroundColor(.secondary)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .deusGlass(in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    .contextMenu(model.enabled ? ContextMenu {
      NativeMenuItemsContentView(items: model.items) { id in
        model.emit("onSelected", id)
      }
    } : nil)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

// MARK: - List

final class NativeListModel: NativeViewModel {
  @Published var items: [NativeListItemModel] = []
  @Published var style: String = "insetGrouped"
  @Published var sectionTitle: String?

  override func apply(params: [String: Any]) {
    items = NativeSerialization.listItems(from: params["items"])
    if let v = params["style"] as? String { style = v }
    sectionTitle = params["sectionTitle"] as? String
  }
}

struct NativeListSwiftUIView: View {
  @ObservedObject var model: NativeListModel

  var body: some View {
    let listContent = List {
      Section {
        ForEach(model.items) { item in
          Button {
            model.emit("onTap", item.id)
          } label: {
            HStack(spacing: 12) {
              if let symbol = item.systemImage, !symbol.isEmpty {
                Image(systemName: symbol)
                  .foregroundColor(.accentColor)
                  .frame(width: 24)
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
                  .font(.subheadline)
                  .foregroundColor(.secondary)
              }
              if item.showDisclosure {
                Image(systemName: "chevron.right")
                  .font(.footnote.weight(.semibold))
                  .foregroundColor(Color(UIColor.tertiaryLabel))
              }
            }
          }
        }
      } header: {
        if let title = model.sectionTitle, !title.isEmpty {
          Text(title)
        }
      }
    }

    switch model.style {
    case "grouped":
      listContent.listStyle(.grouped)
    case "plain":
      listContent.listStyle(.plain)
    case "inset":
      listContent.listStyle(.inset)
    default:
      listContent.listStyle(.insetGrouped)
    }
  }
}
