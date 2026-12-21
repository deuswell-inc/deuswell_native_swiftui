import Flutter
import SwiftUI
import UIKit

// MARK: - Card (SwiftUI native grouped container)

final class NativeCardModel: NativeViewModel {
  @Published var title: String = ""
  @Published var subtitle: String?
  @Published var systemImage: String?
  @Published var cornerRadius: CGFloat = 16

  override func apply(params: [String: Any]) {
    if let v = params["title"] as? String { title = v }
    subtitle = params["subtitle"] as? String
    systemImage = params["systemImage"] as? String
    if let v = params["cornerRadius"] as? NSNumber { cornerRadius = CGFloat(v.doubleValue) }
  }
}

struct NativeCardSwiftUIView: View {
  @ObservedObject var model: NativeCardModel

  var body: some View {
    HStack(spacing: 14) {
      if let symbol = model.systemImage, !symbol.isEmpty {
        Image(systemName: symbol)
          .font(.title2)
          .foregroundColor(.accentColor)
          .frame(width: 36, height: 36)
          .background(Color.accentColor.opacity(0.12))
          .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
      }
      VStack(alignment: .leading, spacing: 4) {
        Text(model.title)
          .font(.headline)
          .foregroundColor(.primary)
        if let subtitle = model.subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(.subheadline)
            .foregroundColor(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      Spacer(minLength: 0)
    }
    .padding(16)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .deusGlass(in: RoundedRectangle(cornerRadius: model.cornerRadius, style: .continuous))
    .contentShape(RoundedRectangle(cornerRadius: model.cornerRadius, style: .continuous))
    .onTapGesture {
      NativeHaptics.impact(.light)
      model.emit("onTap")
    }
  }
}

// MARK: - NavigationBar (Real UIKit UINavigationBar)

final class NativeNavigationBarPlatformView: NSObject, FlutterPlatformView {
  private let navBar = UINavigationBar()
  private let navItem = UINavigationItem()
  private let channel: FlutterMethodChannel
  private var actionIds: [UIBarButtonItem: String] = [:]

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(
      name: "deuswell_native_swiftui/navigation_bar_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    navBar.frame = frame
    navBar.isTranslucent = true
    let appearance = UINavigationBarAppearance()
    appearance.configureWithTransparentBackground()
    appearance.shadowColor = .clear
    navBar.standardAppearance = appearance
    navBar.scrollEdgeAppearance = appearance
    navBar.compactAppearance = appearance
    navBar.items = [navItem]
    if let params = args as? [String: Any] {
      apply(params: params)
    }
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update", let params = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          self?.apply(params: params)
          result(nil)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  deinit {
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView {
    return navBar
  }

  private func apply(params: [String: Any]) {
    navBar.overrideUserInterfaceStyle =
      NativeSerialization.userInterfaceStyle(from: params["colorScheme"] as? String)
    navItem.title = params["title"] as? String ?? ""
    navBar.prefersLargeTitles = params["largeTitle"] as? Bool ?? false
    if let tint = NativeSerialization.uiColor(from: params["tint"]) {
      navBar.tintColor = tint
    }
    actionIds.removeAll()
    let leading = NativeSerialization.barActions(from: params["leadingActions"])
    let trailing = NativeSerialization.barActions(from: params["trailingActions"])
    navItem.leftBarButtonItems = leading.map { makeBarButton($0) }
    navItem.rightBarButtonItems = trailing.map { makeBarButton($0) }
  }

  private func makeBarButton(_ model: NativeBarActionModel) -> UIBarButtonItem {
    let item: UIBarButtonItem
    if let symbol = model.systemImage, !symbol.isEmpty {
      item = UIBarButtonItem(
        image: UIImage(systemName: symbol),
        style: .plain,
        target: self,
        action: #selector(handleAction(_:))
      )
    } else {
      item = UIBarButtonItem(
        title: model.title ?? "",
        style: .plain,
        target: self,
        action: #selector(handleAction(_:))
      )
    }
    item.isEnabled = model.enabled
    actionIds[item] = model.id
    return item
  }

  @objc private func handleAction(_ sender: UIBarButtonItem) {
    guard let id = actionIds[sender] else { return }
    channel.invokeMethod("onAction", arguments: id)
  }
}

final class NativeNavigationBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeNavigationBarPlatformView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

// MARK: - TabBar (Real UIKit UITabBar)

final class NativeTabBarPlatformView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let tabBar = UITabBar()
  private let channel: FlutterMethodChannel
  private var itemIds: [String] = []

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(
      name: "deuswell_native_swiftui/tab_bar_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    tabBar.frame = frame
    tabBar.delegate = self
    let appearance = UITabBarAppearance()
    appearance.configureWithTransparentBackground()
    appearance.shadowColor = .clear
    tabBar.standardAppearance = appearance
    tabBar.scrollEdgeAppearance = appearance
    if let params = args as? [String: Any] {
      apply(params: params)
    }
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update", let params = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          self?.apply(params: params)
          result(nil)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  deinit {
    tabBar.delegate = nil
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView {
    return tabBar
  }

  private func apply(params: [String: Any]) {
    tabBar.overrideUserInterfaceStyle =
      NativeSerialization.userInterfaceStyle(from: params["colorScheme"] as? String)
    let models = NativeSerialization.tabItems(from: params["items"])
    itemIds = models.map { $0.id }
    let uiItems = models.enumerated().map { index, item -> UITabBarItem in
      let tabItem = UITabBarItem(
        title: item.title,
        image: UIImage(systemName: item.systemImage),
        tag: index
      )
      tabItem.badgeValue = item.badge
      return tabItem
    }
    tabBar.setItems(uiItems, animated: false)
    if let tint = NativeSerialization.uiColor(from: params["tint"]) {
      tabBar.tintColor = tint
    }
    if let selectedIndex = params["selectedIndex"] as? Int,
       selectedIndex >= 0 && selectedIndex < uiItems.count {
      tabBar.selectedItem = uiItems[selectedIndex]
    } else if let first = uiItems.first {
      tabBar.selectedItem = first
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    let idx = item.tag
    guard idx >= 0 && idx < itemIds.count else { return }
    channel.invokeMethod("onSelected", arguments: [
      "index": idx,
      "id": itemIds[idx],
    ])
  }
}

final class NativeTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeTabBarPlatformView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

// MARK: - NavigationStack (Self-contained SwiftUI NavigationStack iOS 16+ / NavigationView iOS 15)

final class NativeNavigationStackModel: NativeViewModel {
  @Published var title: String = "Navigation"
  @Published var items: [NativeListItemModel] = []

  override func apply(params: [String: Any]) {
    if let v = params["title"] as? String { title = v }
    items = NativeSerialization.listItems(from: params["items"])
  }
}

struct NativeNavigationStackSwiftUIView: View {
  @ObservedObject var model: NativeNavigationStackModel

  var body: some View {
    if #available(iOS 16.0, *) {
      NavigationStack {
        listBody
          .navigationTitle(model.title)
          .navigationBarTitleDisplayMode(.inline)
      }
    } else {
      NavigationView {
        listBody
          .navigationTitle(model.title)
          .navigationBarTitleDisplayMode(.inline)
      }
      .navigationViewStyle(.stack)
    }
  }

  private var listBody: some View {
    List(model.items) { item in
      NavigationLink {
        VStack(alignment: .leading, spacing: 12) {
          if let symbol = item.systemImage, !symbol.isEmpty {
            Image(systemName: symbol)
              .font(.largeTitle)
              .foregroundColor(.accentColor)
          }
          Text(item.title)
            .font(.title2.bold())
          if let subtitle = item.subtitle, !subtitle.isEmpty {
            Text(subtitle)
              .foregroundColor(.secondary)
          }
          Button("Select \(item.title)") {
            model.emit("onSelect", item.id)
          }
          .buttonStyle(.borderedProminent)
          Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
      } label: {
        HStack(spacing: 12) {
          if let symbol = item.systemImage, !symbol.isEmpty {
            Image(systemName: symbol)
              .foregroundColor(.accentColor)
          }
          VStack(alignment: .leading, spacing: 2) {
            Text(item.title)
            if let subtitle = item.subtitle, !subtitle.isEmpty {
              Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
            }
          }
        }
      }
    }
  }
}
