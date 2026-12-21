import Flutter
import SwiftUI
import UIKit

/// Container `UIView` that protects CoreAnimation and Flutter's
/// `FlutterPlatformViewsController` against invalid (NaN / infinite / negative)
/// frames during platform view creation, resizing, or scrolling.
final class SafeNativeContainerView: UIView {
  var hostedView: UIView? {
    didSet {
      oldValue?.removeFromSuperview()
      if let view = hostedView {
        view.translatesAutoresizingMaskIntoConstraints = true
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(view)
        updateHostedFrame()
      }
    }
  }

  override var frame: CGRect {
    get { super.frame }
    set {
      guard Self.isValid(newValue) else { return }
      super.frame = newValue
    }
  }

  override var bounds: CGRect {
    get { super.bounds }
    set {
      guard Self.isValid(newValue) else { return }
      super.bounds = newValue
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    updateHostedFrame()
  }

  private func updateHostedFrame() {
    guard let hostedView = hostedView, Self.isValid(bounds) else { return }
    let target = CGRect(
      x: 0,
      y: 0,
      width: max(0, bounds.width),
      height: max(0, bounds.height)
    )
    if hostedView.frame != target {
      hostedView.frame = target
    }
  }

  private static func isValid(_ rect: CGRect) -> Bool {
    rect.origin.x.isFinite &&
      rect.origin.y.isFinite &&
      rect.size.width.isFinite &&
      rect.size.height.isFinite &&
      rect.size.width >= 0 &&
      rect.size.height >= 0
  }
}

/// Base class for observable view models managed by `NativeHostingPlatformView`.
/// Subclasses update their published properties from Dart parameter dictionaries
/// while using `isApplyingExternalUpdate` to avoid echoing external updates back
/// over the method channel.
open class NativeViewModel: ObservableObject {
  public var isApplyingExternalUpdate = false
  public var onEmit: ((String, Any?) -> Void)?

  public func apply(params: [String: Any]) {}

  public func handleCommand(method: String, arguments: Any?, result: @escaping FlutterResult) {
    result(FlutterMethodNotImplemented)
  }

  public func emit(_ method: String, _ arguments: Any? = nil) {
    guard !isApplyingExternalUpdate else { return }
    onEmit?(method, arguments)
  }
}

/// Hosts a SwiftUI view inside a `UIHostingController` exposed to Flutter as a
/// `FlutterPlatformView`, wired with a dedicated per-instance `FlutterMethodChannel`.
final class NativeHostingPlatformView<Model: NativeViewModel, Content: View>: NSObject, FlutterPlatformView {
  private let containerView: SafeNativeContainerView
  private let hostingController: UIHostingController<Content>
  private let model: Model
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    viewType: String,
    args: Any?,
    messenger: FlutterBinaryMessenger,
    model: Model,
    @ViewBuilder content: (Model) -> Content
  ) {
    self.model = model
    self.channel = FlutterMethodChannel(
      name: "\(viewType)_\(viewId)",
      binaryMessenger: messenger
    )
    let safeFrame = (frame.origin.x.isFinite && frame.origin.y.isFinite &&
      frame.size.width.isFinite && frame.size.height.isFinite &&
      frame.size.width >= 0 && frame.size.height >= 0) ? frame : .zero
    self.containerView = SafeNativeContainerView(frame: safeFrame)
    self.containerView.backgroundColor = .clear
    self.containerView.clipsToBounds = false

    let params = (args as? [String: Any]) ?? [:]
    model.isApplyingExternalUpdate = true
    model.apply(params: params)
    model.isApplyingExternalUpdate = false

    let rootView = content(model)
    self.hostingController = UIHostingController(rootView: rootView)
    super.init()

    hostingController.overrideUserInterfaceStyle =
      NativeSerialization.userInterfaceStyle(from: params["colorScheme"] as? String)
    hostingController.view.backgroundColor = .clear
    let preserveSafeArea = viewType == "deuswell_native_swiftui/scroll_navigation_view"
      || viewType == "deuswell_native_swiftui/navigation_stack"
    if #available(iOS 16.4, *), !preserveSafeArea {
      hostingController.safeAreaRegions = []
    }
    containerView.hostedView = hostingController.view

    model.onEmit = { [weak self] method, arguments in
      DispatchQueue.main.async {
        self?.channel.invokeMethod(method, arguments: arguments)
      }
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "update", let params = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          self.hostingController.overrideUserInterfaceStyle =
            NativeSerialization.userInterfaceStyle(from: params["colorScheme"] as? String)
          self.model.isApplyingExternalUpdate = true
          self.model.apply(params: params)
          self.model.isApplyingExternalUpdate = false
          result(nil)
        }
      } else {
        DispatchQueue.main.async {
          self.model.handleCommand(method: call.method, arguments: call.arguments, result: result)
        }
      }
    }
  }

  deinit {
    model.onEmit = nil
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView {
    return containerView
  }
}

/// Generic factory for registering SwiftUI-backed `FlutterPlatformView` types.
final class NativeSwiftUIViewFactory<Model: NativeViewModel, Content: View>: NSObject, FlutterPlatformViewFactory {
  private let viewType: String
  private let messenger: FlutterBinaryMessenger
  private let modelBuilder: () -> Model
  private let contentBuilder: (Model) -> Content

  init(
    viewType: String,
    messenger: FlutterBinaryMessenger,
    modelBuilder: @escaping () -> Model,
    contentBuilder: @escaping (Model) -> Content
  ) {
    self.viewType = viewType
    self.messenger = messenger
    self.modelBuilder = modelBuilder
    self.contentBuilder = contentBuilder
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return NativeHostingPlatformView(
      frame: frame,
      viewId: viewId,
      viewType: viewType,
      args: args,
      messenger: messenger,
      model: modelBuilder(),
      content: contentBuilder
    )
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}
