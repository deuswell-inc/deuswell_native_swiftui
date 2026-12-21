import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Runtime capability information reported by the native iOS layer.
class DeusNativeCapabilities {
  const DeusNativeCapabilities({
    required this.isIOS,
    required this.systemVersion,
    required this.supportsGauge,
    required this.supportsMultiDatePicker,
    required this.supportsAnimatedSymbol,
    required this.supportsNavigationStack,
  });

  final bool isIOS;
  final String systemVersion;
  final bool supportsGauge;
  final bool supportsMultiDatePicker;
  final bool supportsAnimatedSymbol;
  final bool supportsNavigationStack;

  static const unsupported = DeusNativeCapabilities(
    isIOS: false,
    systemVersion: 'non-iOS',
    supportsGauge: false,
    supportsMultiDatePicker: false,
    supportsAnimatedSymbol: false,
    supportsNavigationStack: false,
  );
}

/// Provides platform detection and native iOS capability checks.
abstract final class DeusNativePlatformInfo {
  static const MethodChannel _channel =
      MethodChannel('deuswell_native_swiftui/presentations');

  /// Optional override for tests to simulate iOS or non-iOS behavior.
  @visibleForTesting
  static bool? debugIsIOSOverride;

  /// Returns `true` when running on iOS (and not on the web).
  static bool get isIOS =>
      debugIsIOSOverride ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  /// Queries the native plugin for iOS version and SwiftUI API availability.
  static Future<DeusNativeCapabilities> getCapabilities() async {
    if (!isIOS) return DeusNativeCapabilities.unsupported;
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getPlatformInfo');
      if (result == null) return DeusNativeCapabilities.unsupported;
      return DeusNativeCapabilities(
        isIOS: true,
        systemVersion: result['systemVersion'] as String? ?? 'unknown',
        supportsGauge: result['supportsGauge'] as bool? ?? false,
        supportsMultiDatePicker: result['supportsMultiDatePicker'] as bool? ?? false,
        supportsAnimatedSymbol: result['supportsAnimatedSymbol'] as bool? ?? false,
        supportsNavigationStack: result['supportsNavigationStack'] as bool? ?? false,
      );
    } on MissingPluginException {
      return DeusNativeCapabilities.unsupported;
    } on PlatformException {
      return DeusNativeCapabilities.unsupported;
    }
  }
}
