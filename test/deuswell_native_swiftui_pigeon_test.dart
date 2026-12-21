import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deuswell_native_swiftui/deuswell_native_swiftui_pigeon.dart';
import 'package:deuswell_native_swiftui/src/messages.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getPlatformVersion', () async {
    final api = FakeDeuswellNativeSwiftuiPluginApi(platformVersion: '42');
    final plugin = PigeonDeuswellNativeSwiftui(api: api);

    expect(await plugin.getPlatformVersion(), '42');
  });
}

/// Fake implementation of the Pigeon API that provides a pre-set response.
class FakeDeuswellNativeSwiftuiPluginApi implements DeuswellNativeSwiftuiPluginApi {
  FakeDeuswellNativeSwiftuiPluginApi({required this.platformVersion});

  final String platformVersion;

  @override
  Future<String> getPlatformVersion() async {
    return platformVersion;
  }

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
