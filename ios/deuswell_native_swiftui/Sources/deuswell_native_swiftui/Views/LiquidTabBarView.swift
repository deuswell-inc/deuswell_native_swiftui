import Flutter
import SwiftUI
import UIKit

// MARK: - Liquid Glass Tab Bar (Detached Search Circle + Mini-Player Accessory)

final class NativeLiquidTabBarModel: NativeViewModel {
  @Published var items: [NativeTabItemModel] = []
  @Published var selectedIndex: Int = 0
  @Published var style: String = "withSearchButton"
  @Published var searchSystemImage: String = "magnifyingglass"
  @Published var accessoryTitle: String = ""
  @Published var accessorySubtitle: String?
  @Published var accessorySymbol: String = "music.note"
  @Published var accessoryImage: UIImage?
  @Published var accessoryTrailingSymbol: String?
  @Published var accessoryShowSkip15: Bool = true
  @Published var accessoryIsInput: Bool = false
  @Published var accessoryPlaceholder: String = "Posez votre question..."
  @Published var accessoryInputText: String = ""
  @Published var tint: Color?
  @Published var minimized: Bool = false

  override func apply(params: [String: Any]) {
    items = NativeSerialization.tabItems(from: params["items"])
    if let idx = params["selectedIndex"] as? Int { selectedIndex = idx }
    if let s = params["style"] as? String { style = s }
    if let sym = params["searchSystemImage"] as? String { searchSystemImage = sym }
    if let m = params["minimized"] as? Bool, m != minimized {
      withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
        minimized = m
      }
    }
    if let acc = params["accessory"] as? [String: Any] {
      accessoryTitle = acc["title"] as? String ?? ""
      accessorySubtitle = acc["subtitle"] as? String
      accessorySymbol = acc["systemImage"] as? String ?? "music.note"
      if let typed = acc["imageBytes"] as? FlutterStandardTypedData {
        accessoryImage = UIImage(data: typed.data)
      } else {
        accessoryImage = nil
      }
      accessoryTrailingSymbol = acc["trailingSystemImage"] as? String
      accessoryShowSkip15 = acc["showSkip15"] as? Bool ?? true
      accessoryIsInput = acc["isInput"] as? Bool ?? false
      accessoryPlaceholder = acc["placeholder"] as? String ?? "Posez votre question..."
    } else {
      accessoryTitle = ""
      accessorySubtitle = nil
      accessoryImage = nil
      accessoryIsInput = false
    }
    tint = NativeSerialization.color(from: params["tint"])
  }
}

struct NativeLiquidTabBarSwiftUIView: View {
  @ObservedObject var model: NativeLiquidTabBarModel

  private var hasAccessory: Bool {
    (model.style == "withAccessory" || model.style == "withAccessoryAndSearch") &&
      (model.accessoryIsInput || !model.accessoryTitle.isEmpty)
  }

  private var hasSearchButton: Bool {
    model.style == "withSearchButton" || model.style == "withAccessoryAndSearch"
  }

  private var isCompactPill: Bool {
    model.style == "compactPill"
  }

  @Namespace private var glassNamespace
  @Namespace private var lensNamespace
  @State private var isDraggingTabs = false

  var body: some View {
    deusGlassContainer {
      if hasAccessory && model.minimized {
        // Player / accessory mode minimized:
        // [active tab circle] [player capsule] [+ circle on right]
        HStack(spacing: 10) {
          activeTabCircleButton
            .deusGlassMorphID("tabs_pill", in: glassNamespace)
          accessoryBar
            .deusGlassMorphID("accessory_bar", in: glassNamespace)
          searchCircleButton
            .deusGlassMorphID("search_circle", in: glassNamespace)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .bottom)))
      } else if !hasAccessory && model.minimized {
        // No player: minimized shows 2 icons grouped on the left + 1 circular button on the right
        // Same transition for both `std` and `search` (no divergent glassEffectID morph).
        HStack {
          minimizedLeftPairPill
          Spacer(minLength: 10)
          searchCircleButton
        }
        .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .bottom)))
      } else {
        VStack(spacing: 8) {
          if hasAccessory {
            accessoryBar
              .deusGlassMorphID("accessory_bar", in: glassNamespace)
              .transition(
                .opacity
                  .combined(with: .scale(scale: 0.94, anchor: .bottom))
                  .combined(with: .move(edge: .bottom))
              )
          }
          HStack(spacing: 10) {
            if hasAccessory {
              tabsPill
                .deusGlassMorphID("tabs_pill", in: glassNamespace)
              if hasSearchButton {
                searchCircleButton
                  .deusGlassMorphID("search_circle", in: glassNamespace)
              }
            } else {
              tabsPill
              if hasSearchButton {
                searchCircleButton
              }
            }
          }
        }
      }
    }
    .animation(.spring(response: 0.34, dampingFraction: 0.84), value: model.minimized)
    .animation(.spring(response: 0.34, dampingFraction: 0.84), value: model.style)
    .padding(.horizontal, 16)
    .padding(.bottom, 2)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
  }

  @ViewBuilder
  private func deusGlassContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    if #available(iOS 26.0, *) {
      GlassEffectContainer(spacing: 10) {
        content()
      }
    } else {
      content()
    }
  }

  private var minimizedLeftPairPill: some View {
    let activeIdx = model.items.indices.contains(model.selectedIndex) ? model.selectedIndex : 0
    let secondIdx = model.items.indices.contains(activeIdx + 1)
      ? activeIdx + 1
      : (activeIdx > 0 ? activeIdx - 1 : 0)
    let indices = activeIdx == secondIdx ? [activeIdx] : [activeIdx, secondIdx]

    return HStack(spacing: 4) {
      ForEach(indices, id: \.self) { idx in
        let item = model.items[idx]
        let isSelected = idx == model.selectedIndex
        Button {
          withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            model.minimized = false
            model.selectedIndex = idx
          }
          NativeHaptics.selection()
          model.emit("onSelected", [
            "index": idx,
            "id": item.id,
          ])
        } label: {
          VStack(spacing: 2) {
            Image(systemName: item.systemImage)
              .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
            Text(item.title)
              .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
              .lineLimit(1)
          }
          .foregroundColor(isSelected ? (model.tint ?? .accentColor) : .primary)
          .padding(.horizontal, 14)
          .frame(minWidth: 66)
          .frame(height: 50)
          .background(
            isSelected ? Color.primary.opacity(0.09) : Color.clear,
            in: Capsule()
          )
        }
        .buttonStyle(.plain)
      }
    }
    .padding(4)
    .glassCapsuleBackground()
  }

  private var activeTabCircleButton: some View {
    let activeItem = model.items.indices.contains(model.selectedIndex)
      ? model.items[model.selectedIndex]
      : model.items.first
    return Button {
      withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
        model.minimized = false
      }
      if let item = activeItem {
        NativeHaptics.selection()
        model.emit("onSelected", [
          "index": model.selectedIndex,
          "id": item.id,
        ])
      }
    } label: {
      Image(systemName: activeItem?.systemImage ?? "circle.grid.2x2")
        .font(.system(size: 19, weight: .semibold))
        .foregroundColor(model.tint ?? .accentColor)
        .frame(width: 50, height: 50)
        .glassCircleBackground()
    }
    .buttonStyle(.plain)
  }

  @ViewBuilder
  private var accessoryBar: some View {
    if model.accessoryIsInput {
      HStack(spacing: 10) {
        if let uiImage = model.accessoryImage {
          Image(uiImage: uiImage)
            .resizable()
            .scaledToFill()
            .frame(width: 28, height: 28)
            .clipShape(Circle())
        } else {
          Circle()
            .fill(
              LinearGradient(
                colors: [Color.indigo.opacity(0.85), Color.blue.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              )
            )
            .frame(width: 28, height: 28)
            .overlay(
              Image(systemName: model.accessorySymbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            )
        }

        TextField(model.accessoryPlaceholder, text: $model.accessoryInputText)
          .font(.system(size: 14.5))
          .submitLabel(.send)
          .onSubmit {
            let trimmed = model.accessoryInputText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            NativeHaptics.impact(.light)
            model.emit("onAccessorySubmit", trimmed)
            model.accessoryInputText = ""
          }

        if let trailing = model.accessoryTrailingSymbol, !trailing.isEmpty {
          Button {
            let trimmed = model.accessoryInputText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            NativeHaptics.impact(.light)
            model.emit("onAccessorySubmit", trimmed)
            model.accessoryInputText = ""
          } label: {
            Image(systemName: trailing)
              .font(.system(size: 15, weight: .semibold))
              .foregroundColor(model.tint ?? .accentColor)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(.horizontal, 12)
      .frame(height: model.minimized ? 50 : 44)
      .frame(maxWidth: .infinity)
      .glassCapsuleBackground()
    } else {
      Button {
        model.emit("onAccessoryTap")
      } label: {
        HStack(spacing: 10) {
          if let uiImage = model.accessoryImage {
            Image(uiImage: uiImage)
              .resizable()
              .scaledToFill()
              .frame(width: 28, height: 28)
              .clipShape(Circle())
          } else {
            Image(systemName: model.accessorySymbol)
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(.primary)
              .frame(width: 26)
          }
          VStack(alignment: .leading, spacing: 0) {
            Text(model.accessoryTitle)
              .font(.system(size: 13, weight: .semibold))
              .foregroundColor(.primary)
              .lineLimit(1)
            if let subtitle = model.accessorySubtitle, !subtitle.isEmpty {
              Text(subtitle)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .lineLimit(1)
            }
          }
          Spacer(minLength: 8)
          if let trailing = model.accessoryTrailingSymbol, !trailing.isEmpty {
            HStack(spacing: 12) {
              Image(systemName: trailing)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
              if model.accessoryShowSkip15 && !model.minimized {
                Button {
                  NativeHaptics.impact(.light)
                  model.emit("onAccessorySkip15")
                } label: {
                  Image(systemName: "goforward.15")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                }
                .buttonStyle(.plain)
              }
            }
          }
        }
        .padding(.horizontal, 14)
        .frame(height: 50)
        .frame(maxWidth: .infinity)
        .glassCapsuleBackground()
      }
      .buttonStyle(.plain)
    }
  }

  private var tabsPill: some View {
    GeometryReader { geo in
      HStack(spacing: 2) {
        ForEach(Array(model.items.enumerated()), id: \.offset) { index, item in
          let isSelected = index == model.selectedIndex
          Button {
            if model.selectedIndex != index {
              withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
                isDraggingTabs = true
                model.selectedIndex = index
              }
              NativeHaptics.selection()
              model.emit("onSelected", [
                "index": index,
                "id": item.id,
              ])
              DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                  isDraggingTabs = false
                }
              }
            }
          } label: {
            VStack(spacing: 2) {
              Image(systemName: item.systemImage)
                .font(.system(size: isCompactPill ? 20 : 18, weight: isSelected ? .semibold : .regular))
              if !isCompactPill {
                Text(item.title)
                  .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                  .lineLimit(1)
              }
            }
            .foregroundColor(isSelected ? (model.tint ?? .accentColor) : .primary)
            .scaleEffect(isSelected && isDraggingTabs ? 1.08 : 1.0)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
              if isSelected {
                tabSelectionLens
                  .matchedGeometryEffect(id: "active_tab_lens", in: lensNamespace)
              }
            }
            .contentShape(Capsule())
          }
          .buttonStyle(.plain)
        }
      }
      .padding(4)
      .contentShape(Capsule())
      .simultaneousGesture(
        DragGesture(minimumDistance: 6)
          .onChanged { value in
            if !isDraggingTabs {
              withAnimation(.spring(response: 0.22, dampingFraction: 0.74)) {
                isDraggingTabs = true
              }
            }
            let count = model.items.count
            guard count > 0, geo.size.width > 0 else { return }
            let ratio = max(0, min(0.9999, value.location.x / geo.size.width))
            let idx = Int(ratio * CGFloat(count))
            if idx != model.selectedIndex {
              withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) {
                model.selectedIndex = idx
              }
              NativeHaptics.selection()
              model.emit("onSelected", [
                "index": idx,
                "id": model.items[idx].id,
              ])
            }
          }
          .onEnded { _ in
            withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
              isDraggingTabs = false
            }
          }
      )
    }
    .frame(height: isCompactPill ? 56 : 58)
    .glassCapsuleBackground()
  }

  @ViewBuilder
  private var tabSelectionLens: some View {
    if isDraggingTabs {
      if #available(iOS 26.0, *) {
        // Real iOS 26+ Liquid Glass lens ONLY while tapping/dragging so rest state
        // stays 100% identical to minimizedLeftPairPill & the + button in Light/Dark.
        Color.clear
          .glassEffect(.clear.interactive(), in: Capsule())
          .scaleEffect(x: 1.18, y: 1.16)
      } else {
        Capsule()
          .fill(Color.primary.opacity(0.14))
          .scaleEffect(x: 1.12, y: 1.10)
      }
    } else {
      Capsule()
        .fill(Color.primary.opacity(0.09))
    }
  }

  private var searchCircleButton: some View {
    let isClose = model.searchSystemImage == "xmark"
    let compact = hasAccessory && model.minimized
    let size: CGFloat = compact ? 50 : 58
    return Button {
      NativeHaptics.impact(.light)
      model.emit("onSearchTap")
    } label: {
      Image(systemName: isClose ? "plus" : model.searchSystemImage)
        .font(.system(size: compact ? 20 : 22, weight: .medium))
        .foregroundColor(.primary)
        .rotationEffect(.degrees(isClose ? 45 : 0))
        .animation(.spring(response: 0.28, dampingFraction: 0.78), value: isClose)
        .frame(width: size, height: size)
        .glassCircleBackground()
    }
    .buttonStyle(.plain)
  }
}

// MARK: - Genuine iOS 26+ UISegmentedControl Liquid Glass Tab Pill

@available(iOS 26.0, *)
private final class TallLiquidSegmentedControl: UISegmentedControl {
  var targetHeight: CGFloat

  init(targetHeight: CGFloat) {
    self.targetHeight = targetHeight
    super.init(frame: .zero)
  }

  required init?(coder: NSCoder) {
    self.targetHeight = 58
    super.init(coder: coder)
  }

  override var intrinsicContentSize: CGSize {
    var size = super.intrinsicContentSize
    size.height = targetHeight
    return size
  }
}

@available(iOS 26.0, *)
private struct DeusLiquidSegmentedTabBar: UIViewRepresentable {
  let items: [NativeTabItemModel]
  let selectedIndex: Int
  let compact: Bool
  let tint: Color?
  let onSelected: (Int, String) -> Void

  func makeCoordinator() -> Coordinator {
    Coordinator(onSelected: onSelected)
  }

  func makeUIView(context: Context) -> TallLiquidSegmentedControl {
    let control = TallLiquidSegmentedControl(targetHeight: compact ? 56 : 58)
    control.addTarget(
      context.coordinator,
      action: #selector(Coordinator.valueChanged(_:)),
      for: .valueChanged
    )
    updateControl(control, coordinator: context.coordinator)
    return control
  }

  func updateUIView(_ control: TallLiquidSegmentedControl, context: Context) {
    control.targetHeight = compact ? 56 : 58
    context.coordinator.onSelected = onSelected
    updateControl(control, coordinator: context.coordinator)
  }

  func sizeThatFits(
    _ proposal: ProposedViewSize,
    uiView: TallLiquidSegmentedControl,
    context: Context
  ) -> CGSize? {
    CGSize(
      width: proposal.width ?? uiView.intrinsicContentSize.width,
      height: compact ? 56 : 58
    )
  }

  private func updateControl(_ control: UISegmentedControl, coordinator: Coordinator) {
    let traits = control.traitCollection
    let activeColor = (tint.map { UIColor($0) } ?? UIColor.systemBlue).resolvedColor(with: traits)
    let inactiveColor = UIColor.label.resolvedColor(with: traits)
    let signature = items.map { "\($0.id)|\($0.title)|\($0.systemImage)" }
      .joined(separator: ";") + "#compact:\(compact)#sel:\(selectedIndex)#tint:\(tint?.description ?? "")#style:\(traits.userInterfaceStyle.rawValue)"

    let needsRebuild = coordinator.itemIds != items.map { $0.id } ||
      coordinator.lastCompact != compact

    if needsRebuild {
      coordinator.itemIds = items.map { $0.id }
      coordinator.lastCompact = compact
      control.removeAllSegments()
      for (index, item) in items.enumerated() {
        let isSelected = index == selectedIndex
        let img = Self.renderTabSegmentImage(
          title: item.title,
          systemImage: item.systemImage,
          compact: compact,
          color: isSelected ? activeColor : inactiveColor
        )
        control.insertSegment(with: img, at: index, animated: false)
      }
      coordinator.lastSignature = signature
    } else if signature != coordinator.lastSignature {
      coordinator.lastSignature = signature
      // Update images in place so UISegmentedControl keeps its smooth Liquid Glass slide animation.
      for (index, item) in items.enumerated() {
        let isSelected = index == selectedIndex
        let img = Self.renderTabSegmentImage(
          title: item.title,
          systemImage: item.systemImage,
          compact: compact,
          color: isSelected ? activeColor : inactiveColor
        )
        control.setImage(img, forSegmentAt: index)
      }
    }

    // Match minimizedLeftPairPill's exact `Color.primary.opacity(0.09)` selection pill.
    control.selectedSegmentTintColor = UIColor.label.resolvedColor(with: traits).withAlphaComponent(0.09)

    if items.indices.contains(selectedIndex), control.selectedSegmentIndex != selectedIndex {
      control.selectedSegmentIndex = selectedIndex
    }
  }

  private static func renderTabSegmentImage(
    title: String,
    systemImage: String,
    compact: Bool,
    color: UIColor
  ) -> UIImage {
    let symbolConfig = UIImage.SymbolConfiguration(
      pointSize: compact ? 18 : 16,
      weight: .medium
    )
    let symbol = UIImage(systemName: systemImage, withConfiguration: symbolConfig)?
      .withTintColor(color, renderingMode: .alwaysOriginal)

    if compact {
      return symbol ?? UIImage()
    }

    let font = UIFont.systemFont(ofSize: 9.5, weight: .semibold)
    let attrs: [NSAttributedString.Key: Any] = [
      .font: font,
      .foregroundColor: color,
    ]
    let textSize = (title as NSString).size(withAttributes: attrs)
    // Fixed vertical boxes ensure EVERY SF Symbol and label share the exact
    // same baseline across all tabs regardless of individual symbol heights.
    let iconBoxHeight: CGFloat = 22
    let spacing: CGFloat = 2
    let labelBoxHeight: CGFloat = ceil(textSize.height)
    let iconWidth = symbol?.size.width ?? 20
    let width = max(iconWidth, ceil(textSize.width)) + 6
    let height = iconBoxHeight + spacing + labelBoxHeight

    let format = UIGraphicsImageRendererFormat.default()
    format.opaque = false
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
    let rendered = renderer.image { _ in
      if let symbol {
        let iconSize = symbol.size
        let iconX = (width - iconSize.width) / 2
        let iconY = (iconBoxHeight - iconSize.height) / 2
        symbol.draw(in: CGRect(x: iconX, y: iconY, width: iconSize.width, height: iconSize.height))
      }
      let textX = (width - textSize.width) / 2
      let textY = iconBoxHeight + spacing
      (title as NSString).draw(at: CGPoint(x: textX, y: textY), withAttributes: attrs)
    }
    return rendered.withRenderingMode(.alwaysOriginal)
  }

  final class Coordinator: NSObject {
    var onSelected: (Int, String) -> Void
    var itemIds: [String] = []
    var lastCompact: Bool = false
    var lastSignature: String = ""

    init(onSelected: @escaping (Int, String) -> Void) {
      self.onSelected = onSelected
    }

    @objc func valueChanged(_ sender: UISegmentedControl) {
      let idx = sender.selectedSegmentIndex
      guard itemIds.indices.contains(idx) else { return }
      onSelected(idx, itemIds[idx])
    }
  }
}

private extension View {
  func glassCapsuleBackground() -> some View {
    self.deusGlass(in: Capsule())
  }

  func glassCircleBackground() -> some View {
    self.deusGlass(in: Circle())
  }

  @ViewBuilder
  func deusGlassMorphID(_ id: String, in namespace: Namespace.ID) -> some View {
    if #available(iOS 26.0, *) {
      self.glassEffectID(id, in: namespace)
    } else {
      self
    }
  }
}
