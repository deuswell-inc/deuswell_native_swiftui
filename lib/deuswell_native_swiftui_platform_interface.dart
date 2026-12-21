import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:deuswell_native_swiftui/deuswell_native_swiftui_pigeon.dart';

abstract class DeuswellNativeSwiftuiPlatform extends PlatformInterface {
  /// Constructs a DeuswellNativeSwiftuiPlatform.
  DeuswellNativeSwiftuiPlatform() : super(token: _token);

  static final Object _token = Object();

  static DeuswellNativeSwiftuiPlatform _instance = PigeonDeuswellNativeSwiftui();

  /// The instance of [DeuswellNativeSwiftuiPlatform] to use.
  ///
  /// Defaults to [PigeonDeuswellNativeSwiftui].
  static DeuswellNativeSwiftuiPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [DeuswellNativeSwiftuiPlatform] when
  /// they register themselves.
  static set instance(DeuswellNativeSwiftuiPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
