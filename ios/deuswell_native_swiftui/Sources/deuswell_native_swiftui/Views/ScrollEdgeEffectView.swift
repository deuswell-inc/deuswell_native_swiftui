import Flutter
import UIKit

/// Real UIKit Scroll Edge Effect overlay (`UIVisualEffectView` with a smooth
/// `CAGradientLayer` mask) placed behind floating `UINavigationBar` / `UITabBar`
/// chrome so scrolling Flutter content fades softly under the bars — matching
/// iOS 26/27 `.scrollEdgeEffectStyle(.soft)`.
final class DeusScrollEdgeEffectView: UIView {
  private let blurView: UIVisualEffectView
  private let tintGradient = CAGradientLayer()
  private let maskGradient = CAGradientLayer()
  private var edge: String = "top"
  private var isDark: Bool = false

  override init(frame: CGRect) {
    let effect = UIBlurEffect(style: .systemUltraThinMaterial)
    self.blurView = UIVisualEffectView(effect: effect)
    super.init(frame: frame)
    isUserInteractionEnabled = false
    backgroundColor = .clear

    blurView.isUserInteractionEnabled = false
    blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    blurView.frame = bounds
    addSubview(blurView)

    layer.addSublayer(tintGradient)
    blurView.layer.mask = maskGradient
    updateAppearance()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    blurView.frame = bounds
    maskGradient.frame = blurView.bounds
    tintGradient.frame = bounds
  }

  func apply(params: [String: Any]) {
    if let e = params["edge"] as? String { edge = e }
    let scheme = params["colorScheme"] as? String
    isDark = (scheme == "dark")
    let uiStyle = NativeSerialization.userInterfaceStyle(from: scheme)
    overrideUserInterfaceStyle = uiStyle
    blurView.overrideUserInterfaceStyle = uiStyle
    updateAppearance()
  }

  private func updateAppearance() {
    let isTop = (edge != "bottom")
    maskGradient.startPoint = CGPoint(x: 0.5, y: isTop ? 0.0 : 1.0)
    maskGradient.endPoint = CGPoint(x: 0.5, y: isTop ? 1.0 : 0.0)
    maskGradient.colors = [
      UIColor.white.withAlphaComponent(0.95).cgColor,
      UIColor.white.withAlphaComponent(0.75).cgColor,
      UIColor.white.withAlphaComponent(0.35).cgColor,
      UIColor.white.withAlphaComponent(0.0).cgColor,
    ]
    maskGradient.locations = [0.0, 0.38, 0.72, 1.0]

    // Use explicit, non-dynamic colors and blur styles: dynamic UIColors resolved
    // through `.cgColor` follow the *system* trait collection instead of the
    // per-view override, which made the light theme render dark.
    blurView.effect = UIBlurEffect(
      style: isDark ? .systemUltraThinMaterialDark : .systemUltraThinMaterialLight
    )
    let baseColor = isDark
      ? UIColor(red: 0, green: 0, blue: 0, alpha: 1)
      : UIColor(red: 0.949, green: 0.949, blue: 0.969, alpha: 1)
    tintGradient.startPoint = CGPoint(x: 0.5, y: isTop ? 0.0 : 1.0)
    tintGradient.endPoint = CGPoint(x: 0.5, y: isTop ? 1.0 : 0.0)
    tintGradient.colors = [
      baseColor.withAlphaComponent(isTop ? 0.38 : 0.52).cgColor,
      baseColor.withAlphaComponent(isTop ? 0.20 : 0.30).cgColor,
      baseColor.withAlphaComponent(0.05).cgColor,
      baseColor.withAlphaComponent(0.0).cgColor,
    ]
    tintGradient.locations = [0.0, 0.38, 0.72, 1.0]
  }
}

final class DeusScrollEdgePlatformView: NSObject, FlutterPlatformView {
  private let edgeView: DeusScrollEdgeEffectView
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    self.edgeView = DeusScrollEdgeEffectView(frame: frame)
    self.channel = FlutterMethodChannel(
      name: "deuswell_native_swiftui/scroll_edge_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    if let params = args as? [String: Any] {
      edgeView.apply(params: params)
    }
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update", let params = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          self?.edgeView.apply(params: params)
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
    return edgeView
  }
}

final class DeusScrollEdgeFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    return DeusScrollEdgePlatformView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}
