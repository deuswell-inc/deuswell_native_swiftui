import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/deuswell_native_swiftui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    DeusNativePlatformInfo.debugIsIOSOverride = null;
  });

  group('DeusNativeColorCodec', () {
    test('encodes and decodes opaque and translucent colors', () {
      const color = Color(0x80112233);
      final encoded = DeusNativeColorCodec.encode(color);
      expect(encoded, equals(0x80112233));
      final decoded = DeusNativeColorCodec.decode(encoded);
      expect(decoded?.toARGB32(), equals(color.toARGB32()));
    });

    test('handles null safely', () {
      expect(DeusNativeColorCodec.encode(null), isNull);
      expect(DeusNativeColorCodec.decode(null), isNull);
      expect(DeusNativeColorCodec.decode('invalid'), isNull);
    });
  });

  group('DeusNativeDateCodec', () {
    test('encodes and decodes timestamps round-trip', () {
      final date = DateTime(2026, 12, 21, 14, 30);
      final ts = DeusNativeDateCodec.encodeTimestamp(date);
      final decoded = DeusNativeDateCodec.decodeTimestamp(ts);
      expect(decoded, equals(date));
    });

    test('encodes and decodes calendar days without timezone shift', () {
      final day = DateTime(2026, 1, 5);
      final encoded = DeusNativeDateCodec.encodeDay(day);
      expect(encoded, equals('2026-01-05'));
      expect(DeusNativeDateCodec.decodeDay(encoded), equals(day));
    });

    test('encodes sorted unique days list', () {
      final days = [
        DateTime(2026, 5, 10),
        DateTime(2026, 5, 2),
        DateTime(2026, 5, 10),
      ];
      final encoded = DeusNativeDateCodec.encodeDays(days);
      expect(encoded, equals(['2026-05-02', '2026-05-10']));
      expect(DeusNativeDateCodec.decodeDays(encoded), hasLength(2));
    });
  });

  group('Data models', () {
    test('DeusNativeMenuItem serializes cleanly', () {
      const item = DeusNativeMenuItem(
        id: 'del',
        title: 'Delete',
        systemImage: 'trash',
        role: DeusNativeActionStyle.destructive,
      );
      expect(item.toMap(), {
        'id': 'del',
        'title': 'Delete',
        'systemImage': 'trash',
        'role': 'destructive',
        'enabled': true,
      });
    });

    test('DeusNativeListItem and DeusNativeTabItem serialize cleanly', () {
      const row = DeusNativeListItem(id: 'wifi', title: 'Wi-Fi', trailingText: 'On');
      expect(row.toMap()['id'], 'wifi');
      expect(row.toMap()['trailingText'], 'On');

      const tab = DeusNativeTabItem(
        id: 'home',
        title: 'Home',
        systemImage: 'house',
        badge: '2',
      );
      expect(tab.toMap()['badge'], '2');
    });
  });

  group('Non-iOS fallbacks', () {
    testWidgets('renders DeusNativeButton and handles press', (tester) async {
      DeusNativePlatformInfo.debugIsIOSOverride = false;
      var tapped = false;
      await tester.pumpWidget(
        CupertinoApp(
          home: DeusNativeButton(
            label: 'Continue',
            onPressed: () => tapped = true,
          ),
        ),
      );
      await tester.tap(find.text('Continue'));
      expect(tapped, isTrue);
    });

    testWidgets('renders DeusNativeSwitch and emits change', (tester) async {
      DeusNativePlatformInfo.debugIsIOSOverride = false;
      bool? nextValue;
      await tester.pumpWidget(
        CupertinoApp(
          home: DeusNativeSwitch(
            label: 'Enabled',
            value: false,
            onChanged: (v) => nextValue = v,
          ),
        ),
      );
      await tester.tap(find.byType(CupertinoSwitch));
      expect(nextValue, isTrue);
    });

    testWidgets('renders DeusNativeCheckbox and toggles state', (tester) async {
      DeusNativePlatformInfo.debugIsIOSOverride = false;
      bool? nextValue;
      await tester.pumpWidget(
        CupertinoApp(
          home: DeusNativeCheckbox(
            label: 'Accept',
            value: false,
            onChanged: (v) => nextValue = v,
          ),
        ),
      );
      await tester.tap(find.text('Accept'));
      expect(nextValue, isTrue);
    });

    testWidgets('renders DeusNativeScaffold with navigationBar and tabBar',
        (tester) async {
      DeusNativePlatformInfo.debugIsIOSOverride = false;
      int? selectedTab;
      await tester.pumpWidget(
        CupertinoApp(
          home: DeusNativeScaffold(
            navigationBar: const DeusNativeNavigationBar(title: 'Demo'),
            body: const Center(child: Text('Body Content')),
            tabBar: DeusNativeTabBar(
              selectedIndex: 0,
              items: const [
                DeusNativeTabItem(id: 'a', title: 'A', systemImage: 'star'),
                DeusNativeTabItem(id: 'b', title: 'B', systemImage: 'gear'),
              ],
              onSelected: (index, _) => selectedTab = index,
            ),
          ),
        ),
      );
      expect(find.text('Demo'), findsOneWidget);
      expect(find.text('Body Content'), findsOneWidget);
      await tester.tap(find.text('B'));
      expect(selectedTab, equals(1));
    });
  });

  group('iOS PlatformView host wiring', () {
    testWidgets('mounts UiKitView on simulated iOS', (tester) async {
      DeusNativePlatformInfo.debugIsIOSOverride = true;
      await tester.pumpWidget(
        CupertinoApp(
          home: DeusNativeButton(
            label: 'Native',
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(UiKitView), findsOneWidget);
      final uiKitView = tester.widget<UiKitView>(find.byType(UiKitView));
      expect(uiKitView.viewType, equals('deuswell_native_swiftui/button'));
    });
  });
}
