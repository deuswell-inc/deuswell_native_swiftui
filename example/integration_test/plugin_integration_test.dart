import 'package:deuswell_native_swiftui/deuswell_native_swiftui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getCapabilities returns runtime platform info',
      (WidgetTester tester) async {
    final caps = await DeusNativePlatformInfo.getCapabilities();
    expect(caps.systemVersion.isNotEmpty, isTrue);
  });
}
