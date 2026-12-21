import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:flutter/services.dart';

/// Presents genuine native iOS stacked `.pageSheet` cards (with real iOS 26/27
/// continuous corner radius, native spring physics, background scale recession,
/// and multi-sheet stacking) — or falls back to [CupertinoSheetRoute] on non-iOS.
abstract final class DeusNativePageSheet {
  static const MethodChannel _channel = MethodChannel(
    'deuswell_native_swiftui/presentations',
  );

  /// Presents a **real native UIKit `.pageSheet`** on iOS (true iOS 26/27
  /// `preferredCornerRadius: 38`, native Liquid Glass `×` close button,
  /// configurable [detents] & [showGrabber], and real stacked card recession).
  static Future<void> showNative(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? stackButtonTitle,
    List<DeusNativeSheetDetent> detents = const [DeusNativeSheetDetent.large],
    bool showGrabber = false,
    DeusNativeColorScheme colorScheme = DeusNativeColorScheme.system,
  }) async {
    final brightness =
        CupertinoTheme.maybeBrightnessOf(context) ??
        MediaQuery.maybePlatformBrightnessOf(context);
    final scheme = colorScheme == DeusNativeColorScheme.system
        ? (brightness == Brightness.dark ? 'dark' : 'light')
        : colorScheme.name;

    if (!DeusNativePlatformInfo.isIOS) {
      await push<void>(
        context,
        builder: (_) => CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(middle: Text(title)),
          child: Center(child: Text(subtitle ?? title)),
        ),
      );
      return;
    }

    await _channel.invokeMethod<void>('showPageSheet', {
      'title': title,
      'subtitle': subtitle,
      'stackButtonTitle': stackButtonTitle,
      'detents': detents.map((e) => e.name).toList(),
      'showGrabber': showGrabber,
      'colorScheme': scheme,
    });
  }

  /// Pushes an arbitrary Flutter widget subtree using [CupertinoSheetRoute]
  /// (`scrollableBuilder`, no deprecated APIs).
  static Future<T?> push<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool enableDrag = true,
  }) {
    return Navigator.of(context).push<T>(
      CupertinoSheetRoute<T>(
        scrollableBuilder: (ctx, _) => builder(ctx),
        enableDrag: enableDrag,
      ),
    );
  }
}
