import Flutter
import SwiftUI
import UIKit

/// Handles imperative native iOS presentations (`UIAlertController`,
/// `UISheetPresentationController`, and popover `UIHostingController`).
final class NativePresentationsHandler: NSObject, UIAdaptivePresentationControllerDelegate, UIPopoverPresentationControllerDelegate {
  private var activeResult: FlutterResult?

  private func finish(_ value: String?) {
    guard let callback = activeResult else { return }
    activeResult = nil
    callback(value)
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
    let keyWindow = scenes
      .filter { $0.activationState == .foregroundActive }
      .flatMap { $0.windows }
      .first(where: { $0.isKeyWindow })
      ?? scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
    var current = keyWindow?.rootViewController
    while let presented = current?.presentedViewController {
      current = presented
    }
    return current
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformInfo":
      var supports16 = false
      var supports17 = false
      if #available(iOS 16.0, *) { supports16 = true }
      if #available(iOS 17.0, *) { supports17 = true }
      result([
        "systemVersion": "iOS \(UIDevice.current.systemVersion)",
        "supportsGauge": supports16,
        "supportsMultiDatePicker": supports16,
        "supportsAnimatedSymbol": supports17,
        "supportsNavigationStack": supports16,
      ])

    case "showAlert":
      guard let args = call.arguments as? [String: Any],
            let title = args["title"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing alert title", details: nil))
        return
      }
      let message = args["message"] as? String
      let actions = NativeSerialization.menuItems(from: args["actions"])
      let style = NativeSerialization.userInterfaceStyle(from: args["colorScheme"] as? String)
      showAlertController(style: .alert, title: title, message: message, actions: actions, uiStyle: style, result: result)

    case "showActionSheet":
      let args = call.arguments as? [String: Any] ?? [:]
      let title = args["title"] as? String
      let message = args["message"] as? String
      let actions = NativeSerialization.menuItems(from: args["actions"])
      let style = NativeSerialization.userInterfaceStyle(from: args["colorScheme"] as? String)
      showAlertController(style: .actionSheet, title: title, message: message, actions: actions, uiStyle: style, result: result)

    case "showSheet":
      let args = call.arguments as? [String: Any] ?? [:]
      showSheet(args: args, result: result)

    case "showPopover":
      let args = call.arguments as? [String: Any] ?? [:]
      showPopover(args: args, result: result)

    case "showPageSheet":
      let args = call.arguments as? [String: Any] ?? [:]
      showPageSheet(args: args, result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func showAlertController(
    style: UIAlertController.Style,
    title: String?,
    message: String?,
    actions: [NativeMenuItemModel],
    uiStyle: UIUserInterfaceStyle,
    result: @escaping FlutterResult
  ) {
    guard let presenter = topViewController() else {
      result(nil)
      return
    }
    let alert = UIAlertController(title: title, message: message, preferredStyle: style)
    alert.overrideUserInterfaceStyle = uiStyle
    for item in actions {
      let actionStyle: UIAlertAction.Style
      switch item.role {
      case "cancel": actionStyle = .cancel
      case "destructive": actionStyle = .destructive
      default: actionStyle = .default
      }
      let action = UIAlertAction(title: item.title, style: actionStyle) { _ in
        result(item.id)
      }
      action.isEnabled = item.enabled
      alert.addAction(action)
    }
    if actions.isEmpty {
      alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in result(nil) })
    }
    if style == .actionSheet, let popover = alert.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
      popover.permittedArrowDirections = []
    }
    presenter.present(alert, animated: true)
  }

  private func showSheet(args: [String: Any], result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(nil)
      return
    }
    finish(nil)
    activeResult = result

    let title = args["title"] as? String ?? ""
    let message = args["message"] as? String
    let actions = NativeSerialization.menuItems(from: args["actions"])
    let detentNames = args["detents"] as? [String] ?? ["medium", "large"]
    let showGrabber = args["showGrabber"] as? Bool ?? true

    let schemeName = args["colorScheme"] as? String
    let uiStyle = NativeSerialization.userInterfaceStyle(from: schemeName)
    let swiftUIScheme = NativeSerialization.colorScheme(from: schemeName)

    var hosting: UIHostingController<NativePresentationCardView>?
    let view = NativePresentationCardView(
      title: title,
      message: message,
      actions: actions,
      preferredScheme: swiftUIScheme,
      onSelect: { [weak self] id in
        hosting?.dismiss(animated: true) {
          self?.finish(id)
        }
      },
      onClose: { [weak self] in
        hosting?.dismiss(animated: true) {
          self?.finish(nil)
        }
      }
    )
    let controller = UIHostingController(rootView: view)
    hosting = controller
    controller.overrideUserInterfaceStyle = uiStyle
    if #available(iOS 17.0, *) {
      controller.traitOverrides.userInterfaceStyle = uiStyle
    }
    controller.view.backgroundColor = .clear
    controller.presentationController?.delegate = self

    if let sheet = controller.sheetPresentationController {
      var detents: [UISheetPresentationController.Detent] = []
      for name in detentNames {
        if name == "medium" { detents.append(.medium()) }
        if name == "large" { detents.append(.large()) }
      }
      sheet.detents = detents.isEmpty ? [.medium(), .large()] : detents
      sheet.selectedDetentIdentifier = detentNames.first == "large" ? .large : .medium
      sheet.prefersScrollingExpandsWhenScrolledToEdge = false
      sheet.prefersGrabberVisible = showGrabber
    }

    presenter.present(controller, animated: true)
    controller.presentationController?.containerView?.overrideUserInterfaceStyle = uiStyle
  }

  private func showPopover(args: [String: Any], result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(nil)
      return
    }
    finish(nil)
    activeResult = result

    let title = args["title"] as? String ?? ""
    let message = args["message"] as? String
    let actions = NativeSerialization.menuItems(from: args["actions"])
    let arrowName = args["arrowDirection"] as? String ?? "any"
    let rectDict = args["sourceRect"] as? [String: Any] ?? [:]
    let x = (rectDict["x"] as? NSNumber)?.doubleValue ?? Double(presenter.view.bounds.midX)
    let y = (rectDict["y"] as? NSNumber)?.doubleValue ?? Double(presenter.view.bounds.midY)
    let w = (rectDict["width"] as? NSNumber)?.doubleValue ?? 1
    let h = (rectDict["height"] as? NSNumber)?.doubleValue ?? 1

    let schemeName = args["colorScheme"] as? String
    let uiStyle = NativeSerialization.userInterfaceStyle(from: schemeName)
    let swiftUIScheme = NativeSerialization.colorScheme(from: schemeName)

    var hosting: UIHostingController<NativePopoverContentView>?
    let view = NativePopoverContentView(
      title: title,
      message: message,
      actions: actions,
      preferredScheme: swiftUIScheme,
      onSelect: { [weak self] id in
        hosting?.dismiss(animated: true) {
          self?.finish(id)
        }
      }
    )
    let controller = UIHostingController(rootView: view)
    hosting = controller
    controller.overrideUserInterfaceStyle = uiStyle
    if #available(iOS 17.0, *) {
      controller.traitOverrides.userInterfaceStyle = uiStyle
    }
    controller.view.backgroundColor = .clear
    controller.modalPresentationStyle = .popover
    controller.preferredContentSize = CGSize(width: 280, height: actions.isEmpty ? 120 : 120 + actions.count * 44)

    if let popover = controller.popoverPresentationController {
      popover.delegate = self
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(x: x, y: y, width: max(1, w), height: max(1, h))
      switch arrowName {
      case "up": popover.permittedArrowDirections = .up
      case "down": popover.permittedArrowDirections = .down
      case "left": popover.permittedArrowDirections = .left
      case "right": popover.permittedArrowDirections = .right
      default: popover.permittedArrowDirections = .any
      }
    }

    presenter.present(controller, animated: true)
    controller.presentationController?.containerView?.overrideUserInterfaceStyle = uiStyle
  }

  private func showPageSheet(args: [String: Any], result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(nil)
      return
    }
    let title = args["title"] as? String ?? ""
    let subtitle = args["subtitle"] as? String
    let stackButtonTitle = args["stackButtonTitle"] as? String
    let detentNames = args["detents"] as? [String] ?? ["large"]
    let showGrabber = args["showGrabber"] as? Bool ?? false
    let schemeName = args["colorScheme"] as? String
    let uiStyle = NativeSerialization.userInterfaceStyle(from: schemeName)
    let swiftUIScheme = NativeSerialization.colorScheme(from: schemeName)

    var hosting: UIHostingController<DeusNativePageSheetView>?
    let view = DeusNativePageSheetView(
      title: title,
      subtitle: subtitle,
      stackButtonTitle: stackButtonTitle,
      preferredScheme: swiftUIScheme,
      onClose: {
        hosting?.dismiss(animated: true) {
          result(nil)
        }
      },
      onStackAnother: { [weak self] in
        guard let self = self else { return }
        self.showPageSheet(
          args: [
            "title": "Score d’effort",
            "subtitle": "Feuille native UIKit empilée sur la précédente. Glisse vers le bas pour revenir.",
            "colorScheme": schemeName ?? "dark",
          ],
          result: { _ in }
        )
      }
    )
    let controller = UIHostingController(rootView: view)
    hosting = controller
    controller.modalPresentationStyle = .pageSheet
    controller.overrideUserInterfaceStyle = uiStyle
    if #available(iOS 17.0, *) {
      controller.traitOverrides.userInterfaceStyle = uiStyle
    }
    controller.view.backgroundColor = .clear
    if let sheet = controller.sheetPresentationController {
      var parsedDetents: [UISheetPresentationController.Detent] = []
      for name in detentNames {
        if name == "medium" { parsedDetents.append(.medium()) }
        if name == "large" { parsedDetents.append(.large()) }
      }
      sheet.detents = parsedDetents.isEmpty ? [.large()] : parsedDetents
      sheet.selectedDetentIdentifier = detentNames.first == "medium" ? .medium : .large
      sheet.prefersScrollingExpandsWhenScrolledToEdge = false
      sheet.prefersGrabberVisible = showGrabber
      if #available(iOS 26.0, *) {
        sheet.preferredCornerRadius = 38
      } else {
        sheet.preferredCornerRadius = 24
      }
    }
    presenter.present(controller, animated: true)
    controller.presentationController?.containerView?.overrideUserInterfaceStyle = uiStyle
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    finish(nil)
  }

  func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
    return .none
  }
}

private struct NativePresentationCardView: View {
  let title: String
  let message: String?
  let actions: [NativeMenuItemModel]
  let preferredScheme: ColorScheme?
  let onSelect: (String) -> Void
  let onClose: () -> Void

  var body: some View {
    Group {
      if #available(iOS 16.0, *) {
        NavigationStack {
          listBody
        }
      } else {
        NavigationView {
          listBody
        }
      }
    }
    .preferredColorScheme(preferredScheme)
  }

  @ViewBuilder
  private var listBody: some View {
    let isDark = preferredScheme == .dark
    let pageBg = isDark
      ? Color(red: 0.07, green: 0.07, blue: 0.08)
      : Color(UIColor.systemGroupedBackground)
    let rowBg = isDark
      ? Color(red: 0.14, green: 0.14, blue: 0.16)
      : Color(UIColor.secondarySystemGroupedBackground)

    List {
      if let message = message, !message.isEmpty {
        Section {
          Text(message)
            .foregroundColor(isDark ? Color.white.opacity(0.75) : .secondary)
        }
        .listRowBackground(rowBg)
      }
      if !actions.isEmpty {
        Section {
          ForEach(actions) { item in
            Button(role: item.role == "destructive" ? .destructive : nil) {
              onSelect(item.id)
            } label: {
              HStack {
                if let symbol = item.systemImage {
                  Image(systemName: symbol)
                }
                Text(item.title)
              }
            }
            .disabled(!item.enabled)
          }
        }
        .listRowBackground(rowBg)
      }
    }
    .listStyle(.insetGrouped)
    .applyHiddenScrollBackground()
    .background(pageBg)
    .applyScrollEdge(style: "soft")
    .navigationTitle(title)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button("Close", action: onClose)
      }
    }
  }
}

private extension View {
  @ViewBuilder
  func applyHiddenScrollBackground() -> some View {
    if #available(iOS 16.0, *) {
      self.scrollContentBackground(.hidden)
    } else {
      self
    }
  }
}

private struct NativePopoverContentView: View {
  let title: String
  let message: String?
  let actions: [NativeMenuItemModel]
  let preferredScheme: ColorScheme?
  let onSelect: (String) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(title)
        .font(.headline)
      if let message = message, !message.isEmpty {
        Text(message)
          .font(.subheadline)
          .foregroundColor(.secondary)
      }
      if !actions.isEmpty {
        Divider()
        ForEach(actions) { item in
          Button(role: item.role == "destructive" ? .destructive : nil) {
            onSelect(item.id)
          } label: {
            HStack {
              if let symbol = item.systemImage {
                Image(systemName: symbol)
              }
              Text(item.title)
              Spacer()
            }
            .contentShape(Rectangle())
          }
          .disabled(!item.enabled)
        }
      }
    }
    .padding(16)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(
      preferredScheme == .dark
        ? Color(red: 0.11, green: 0.11, blue: 0.12)
        : Color(UIColor.systemBackground)
    )
    .preferredColorScheme(preferredScheme)
  }
}

private struct DeusNativePageSheetView: View {
  let title: String
  let subtitle: String?
  let stackButtonTitle: String?
  let preferredScheme: ColorScheme?
  let onClose: () -> Void
  let onStackAnother: () -> Void

  var body: some View {
    Group {
      if #available(iOS 16.0, *) {
        NavigationStack { contentBody }
      } else {
        NavigationView { contentBody }
      }
    }
    .preferredColorScheme(preferredScheme)
  }

  @ViewBuilder
  private var contentBody: some View {
    let isDark = preferredScheme == .dark
    let pageBg = isDark
      ? Color(red: 0.11, green: 0.11, blue: 0.13)
      : Color(UIColor.systemGroupedBackground)

    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        if let subtitle = subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(.body)
            .foregroundColor(.secondary)
        }

        VStack(alignment: .leading, spacing: 8) {
          Text("Vraie feuille UIKit .pageSheet")
            .font(.headline)
          Text("Utilise le vrai rayon continu iOS 26/27 (38pt), l’empilement natif et la physique de glissement système.")
            .font(.subheadline)
            .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .deusGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))

        if let stackTitle = stackButtonTitle, !stackTitle.isEmpty {
          Button(action: onStackAnother) {
            Label(stackTitle, systemImage: "rectangle.stack.badge.plus")
              .frame(maxWidth: .infinity)
              .padding(.vertical, 6)
          }
          .buttonStyle(.borderedProminent)
        }
      }
      .padding(18)
    }
    .background(pageBg)
    .applyScrollEdge(style: "soft")
    .navigationTitle(title)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .navigationBarLeading) {
        Button {
          NativeHaptics.impact(.light)
          onClose()
        } label: {
          Image(systemName: "xmark")
        }
      }
    }
  }
}
