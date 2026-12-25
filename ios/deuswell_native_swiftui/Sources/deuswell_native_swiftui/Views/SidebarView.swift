import SwiftUI
import UIKit

// MARK: - Native SwiftUI Sidebar (iPad / Tablet — iOS 26+ Liquid Glass)
// Morphs smoothly between a left floating sidebar and a compact top app bar
// capsule when the user taps the `sidebar.left` button (like App Store / Music on iPadOS 26+).

struct DeusSidebarItemModel: Identifiable, Equatable {
  let id: String
  let title: String
  let systemImage: String
  let badge: String?
  let section: String?
}

struct DeusSidebarSectionGroup: Identifiable {
  let id: String
  let title: String?
  let items: [DeusSidebarItemModel]
}

final class DeusSidebarModel: NativeViewModel {
  @Published var title: String = ""
  @Published var items: [DeusSidebarItemModel] = []
  @Published var selectedId: String?
  @Published var searchText: String = ""
  @Published var searchPlaceholder: String = "Rechercher"
  @Published var showSearch: Bool = false
  @Published var collapsible: Bool = true
  @Published var isCollapsed: Bool = false
  @Published var tint: Color?

  override func apply(params: [String: Any]) {
    if let v = params["title"] as? String { title = v }
    if let raw = params["items"] as? [[String: Any]] {
      items = raw.compactMap { dict in
        guard let id = dict["id"] as? String,
              let label = dict["title"] as? String else { return nil }
        return DeusSidebarItemModel(
          id: id,
          title: label,
          systemImage: dict["systemImage"] as? String ?? "circle",
          badge: dict["badge"] as? String,
          section: dict["section"] as? String
        )
      }
    }
    if let sel = params["selectedId"] as? String, sel != selectedId {
      withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
        selectedId = sel
      }
    }
    if let q = params["searchText"] as? String { searchText = q }
    if let p = params["searchPlaceholder"] as? String { searchPlaceholder = p }
    if let s = params["showSearch"] as? Bool { showSearch = s }
    if let c = params["collapsible"] as? Bool { collapsible = c }
    if let collapsed = params["isCollapsed"] as? Bool, collapsed != isCollapsed {
      withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
        isCollapsed = collapsed
      }
    }
    tint = NativeSerialization.color(from: params["tint"])
  }

  var filteredItems: [DeusSidebarItemModel] {
    let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return items }
    return items.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
  }

  var groupedSections: [DeusSidebarSectionGroup] {
    var order: [String] = []
    var buckets: [String: [DeusSidebarItemModel]] = [:]
    for item in filteredItems {
      let key = item.section ?? ""
      if buckets[key] == nil {
        order.append(key)
        buckets[key] = []
      }
      buckets[key]?.append(item)
    }
    return order.map { key in
      DeusSidebarSectionGroup(
        id: key.isEmpty ? "__default__" : key,
        title: key.isEmpty ? nil : key,
        items: buckets[key] ?? []
      )
    }
  }
}

struct DeusSidebarSwiftUIView: View {
  @ObservedObject var model: DeusSidebarModel
  @Namespace private var sidebarLensNamespace
  @Namespace private var morphNamespace

  var body: some View {
    Group {
      if #available(iOS 26.0, *) {
        GlassEffectContainer(spacing: 10) {
          if model.isCollapsed {
            collapsedTopAppBar
          } else {
            expandedSidebarPanel
              .glassEffectID("sidebar_shell", in: morphNamespace)
              .glassEffectTransition(.matchedGeometry)
          }
        }
      } else {
        if model.isCollapsed {
          collapsedTopAppBar
        } else {
          expandedSidebarPanel
        }
      }
    }
    .animation(.spring(response: 0.42, dampingFraction: 0.78), value: model.isCollapsed)
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity,
      alignment: model.isCollapsed ? .top : .topLeading
    )
  }

  // MARK: - Collapsed floating top App Bar (App Store / iPadOS 26+ style)

  private var collapsedTopAppBar: some View {
    HStack(spacing: 10) {
      if model.collapsible {
        collapseToggleButton
          .deusSidebarMorphID("sidebar_toggle", in: morphNamespace)
      }

      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 4) {
          ForEach(model.items) { item in
            topBarItem(item)
          }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
      }
      .frame(height: 46)
      .deusSidebarGlass(in: Capsule(), interactive: true)
      .deusSidebarMorphID("sidebar_shell", in: morphNamespace)

      if model.showSearch {
        Button {
          NativeHaptics.impact(.light)
          toggleCollapsed(to: false)
        } label: {
          Image(systemName: "magnifyingglass")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.primary)
            .frame(width: 46, height: 46)
            .deusSidebarGlass(in: Circle(), interactive: true)
        }
        .buttonStyle(.plain)
        .deusSidebarMorphID("sidebar_search", in: morphNamespace)
      }
    }
    .padding(.horizontal, 4)
    .padding(.top, 4)
    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topLeading)))
  }

  @ViewBuilder
  private func topBarItem(_ item: DeusSidebarItemModel) -> some View {
    let isSelected = model.selectedId == item.id
    let accent = model.tint ?? Color.accentColor

    Button {
      if model.selectedId != item.id {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
          model.selectedId = item.id
        }
        NativeHaptics.selection()
        model.emit("onSelected", item.id)
      }
    } label: {
      HStack(spacing: 6) {
        Image(systemName: item.systemImage)
          .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
        Text(item.title)
          .font(.system(size: 13.5, weight: isSelected ? .semibold : .medium))
          .lineLimit(1)
      }
      .foregroundColor(isSelected ? accent : .primary)
      .padding(.horizontal, 12)
      .frame(height: 38)
      .contentShape(Capsule())
      .background {
        if isSelected {
          activeSelectionLens(accent: accent)
            .matchedGeometryEffect(id: "sidebar_active_lens", in: sidebarLensNamespace)
        }
      }
    }
    .buttonStyle(.plain)
  }

  // MARK: - Expanded floating Sidebar

  private var expandedSidebarPanel: some View {
    let panel = VStack(spacing: 0) {
      HStack(spacing: 8) {
        if !model.title.isEmpty {
          Text(model.title)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.primary)
            .lineLimit(1)
        }
        Spacer(minLength: 4)
        if model.collapsible {
          collapseToggleButton
            .deusSidebarMorphID("sidebar_toggle", in: morphNamespace)
        }
      }
      .padding(.horizontal, 14)
      .padding(.top, 12)
      .padding(.bottom, model.showSearch ? 8 : 6)

      if model.showSearch {
        searchField
          .deusSidebarMorphID("sidebar_search", in: morphNamespace)
          .padding(.horizontal, 12)
          .padding(.bottom, 8)
      }

      sidebarList
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

    return panel
      .deusSidebarPanelGlass()
      .padding(4)
      .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topLeading)))
  }

  private var collapseToggleButton: some View {
    Button {
      NativeHaptics.impact(.light)
      toggleCollapsed(to: !model.isCollapsed)
    } label: {
      toggleSymbolImage
        .font(.system(size: 16, weight: .medium))
        .foregroundColor(.primary)
        .frame(width: model.isCollapsed ? 46 : 36, height: model.isCollapsed ? 46 : 36)
        .deusSidebarGlass(in: Circle(), interactive: true)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(model.isCollapsed ? "Afficher la barre latérale" : "Réduire la barre latérale")
  }

  @ViewBuilder
  private var toggleSymbolImage: some View {
    let symbol = Image(systemName: model.isCollapsed ? "sidebar.left" : "rectangle.topthird.inset.filled")
    if #available(iOS 17.0, *) {
      symbol.contentTransition(.symbolEffect(.replace))
    } else {
      symbol
    }
  }

  private func toggleCollapsed(to next: Bool) {
    withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
      model.isCollapsed = next
    }
    model.emit("onCollapsedChanged", next)
  }

  @ViewBuilder
  private var searchField: some View {
    let fieldContent = HStack(spacing: 8) {
      Image(systemName: "magnifyingglass")
        .font(.system(size: 14, weight: .medium))
        .foregroundColor(.secondary)
      TextField(model.searchPlaceholder, text: $model.searchText)
        .font(.system(size: 14.5))
        .onChange(of: model.searchText) { newValue in
          model.emit("onSearchChanged", newValue)
        }
      if !model.searchText.isEmpty {
        Button {
          model.searchText = ""
          model.emit("onSearchChanged", "")
        } label: {
          Image(systemName: "xmark.circle.fill")
            .font(.system(size: 14))
            .foregroundColor(.secondary)
        }
        .buttonStyle(.plain)
      }
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 8)

    fieldContent.deusSidebarGlass(in: Capsule(), interactive: true)
  }

  private var sidebarList: some View {
    ScrollView(.vertical, showsIndicators: false) {
      LazyVStack(alignment: .leading, spacing: 4) {
        ForEach(model.groupedSections) { group in
          if let sectionTitle = group.title {
            Text(sectionTitle.uppercased())
              .font(.system(size: 11, weight: .semibold))
              .foregroundColor(.secondary)
              .padding(.horizontal, 16)
              .padding(.top, 12)
              .padding(.bottom, 4)
          }
          ForEach(group.items) { item in
            sidebarRow(item)
          }
        }
      }
      .padding(.horizontal, 8)
      .padding(.bottom, 12)
    }
  }

  @ViewBuilder
  private func sidebarRow(_ item: DeusSidebarItemModel) -> some View {
    let isSelected = model.selectedId == item.id
    let accent = model.tint ?? Color.accentColor

    Button {
      if model.selectedId != item.id {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
          model.selectedId = item.id
        }
        NativeHaptics.selection()
        model.emit("onSelected", item.id)
      }
    } label: {
      HStack(spacing: 10) {
        Image(systemName: item.systemImage)
          .font(.system(size: 15.5, weight: isSelected ? .semibold : .regular))
          .foregroundColor(isSelected ? accent : .primary)
          .frame(width: 22)
        Text(item.title)
          .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
          .foregroundColor(isSelected ? accent : .primary)
          .lineLimit(1)
        Spacer(minLength: 4)
        if let badge = item.badge, !badge.isEmpty {
          badgeView(badge, isSelected: isSelected)
        }
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 9)
      .contentShape(Capsule())
      .background {
        if isSelected {
          activeSelectionLens(accent: accent)
            .matchedGeometryEffect(id: "sidebar_active_lens", in: sidebarLensNamespace)
        }
      }
    }
    .buttonStyle(.plain)
  }

  @ViewBuilder
  private func activeSelectionLens(accent: Color) -> some View {
    if #available(iOS 26.0, *) {
      Color.clear
        .glassEffect(.regular.tint(accent.opacity(0.18)).interactive(), in: Capsule())
    } else {
      Capsule()
        .fill(accent.opacity(0.14))
    }
  }

  @ViewBuilder
  private func badgeView(_ text: String, isSelected: Bool) -> some View {
    let label = Text(text)
      .font(.system(size: 12, weight: .semibold))
      .foregroundColor(isSelected ? (model.tint ?? .accentColor) : .secondary)
      .padding(.horizontal, 8)
      .padding(.vertical, 2)

    if #available(iOS 26.0, *) {
      label.glassEffect(.regular, in: Capsule())
    } else {
      label.background(Color.primary.opacity(0.08), in: Capsule())
    }
  }
}

private extension View {
  @ViewBuilder
  func deusSidebarGlass<S: Shape>(in shape: S, interactive: Bool = true) -> some View {
    if #available(iOS 26.0, *) {
      self.deusGlass(in: shape, interactive: interactive)
    } else {
      self.background(Color.primary.opacity(0.08), in: shape)
    }
  }

  @ViewBuilder
  func deusSidebarPanelGlass() -> some View {
    if #available(iOS 26.0, *) {
      self.deusGlass(
        in: RoundedRectangle(cornerRadius: 26, style: .continuous),
        interactive: false
      )
    } else {
      self
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 18, style: .continuous)
            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
        )
    }
  }

  @ViewBuilder
  func deusSidebarMorphID(_ id: String, in namespace: Namespace.ID) -> some View {
    if #available(iOS 26.0, *) {
      self
        .glassEffectID(id, in: namespace)
        .glassEffectTransition(.matchedGeometry)
    } else {
      self
    }
  }
}
