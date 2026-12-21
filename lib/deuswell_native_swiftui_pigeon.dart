import 'package:flutter/foundation.dart';

import 'package:deuswell_native_swiftui/deuswell_native_swiftui_platform_interface.dart';
import 'package:deuswell_native_swiftui/src/messages.g.dart';

/// An implementation of [DeuswellNativeSwiftuiPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonDeuswellNativeSwiftui extends DeuswellNativeSwiftuiPlatform {
  /// Creates a new plugin implementation instance.
  PigeonDeuswellNativeSwiftui({@visibleForTesting DeuswellNativeSwiftuiPluginApi? api})
    : _hostApi = api ?? DeuswellNativeSwiftuiPluginApi();

  final DeuswellNativeSwiftuiPluginApi _hostApi;

  @override
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }
}
