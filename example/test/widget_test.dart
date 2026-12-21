import 'package:deuswell_native_swiftui_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Showcase app renders initial Controls catalog tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NativeShowcaseApp());
    expect(find.text('Controls'), findsWidgets);
    expect(find.text('DeusNativeButton'), findsOneWidget);
    expect(find.text('DeusNativeSlider'), findsOneWidget);
  });
}
