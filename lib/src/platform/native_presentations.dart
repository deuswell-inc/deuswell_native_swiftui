import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:flutter/services.dart';

/// Imperative native iOS presentations anchored to the top-most
/// `UIViewController`. On non-iOS platforms, falls back to Flutter Cupertino
/// dialogs/sheets so callers always receive a valid return value.
abstract final class DeusNativePresentations {
  static const MethodChannel _channel = MethodChannel(
    'deuswell_native_swiftui/presentations',
  );

  static String _resolveColorScheme(BuildContext context) {
    final brightness =
        CupertinoTheme.maybeBrightnessOf(context) ??
        MediaQuery.maybePlatformBrightnessOf(context);
    return brightness == Brightness.dark ? 'dark' : 'light';
  }

  /// Presents a native iOS alert (`UIAlertController`, `.alert`).
  ///
  /// Returns the selected action's [DeusNativeMenuItem.id], or `null` if dismissed.
  static Future<String?> showAlert(
    BuildContext context, {
    required String title,
    String? message,
    required List<DeusNativeMenuItem> actions,
    DeusNativeColorScheme colorScheme = DeusNativeColorScheme.system,
  }) async {
    final scheme = colorScheme == DeusNativeColorScheme.system
        ? _resolveColorScheme(context)
        : colorScheme.name;
    if (!DeusNativePlatformInfo.isIOS) {
      return showCupertinoDialog<String>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(title),
          content: message != null ? Text(message) : null,
          actions: [
            for (final action in actions)
              CupertinoDialogAction(
                isDefaultAction: action.role == DeusNativeActionStyle.cancel,
                isDestructiveAction:
                    action.role == DeusNativeActionStyle.destructive,
                onPressed: action.enabled
                    ? () => Navigator.of(ctx).pop(action.id)
                    : null,
                child: Text(action.title),
              ),
          ],
        ),
      );
    }

    return _channel.invokeMethod<String>('showAlert', {
      'title': title,
      'message': message,
      'actions': actions.map((e) => e.toMap()).toList(),
      'colorScheme': scheme,
    });
  }

  /// Presents a native iOS action sheet (`UIAlertController`, `.actionSheet`).
  ///
  /// Returns the selected action's [DeusNativeMenuItem.id], or `null` if cancelled.
  static Future<String?> showActionSheet(
    BuildContext context, {
    String? title,
    String? message,
    required List<DeusNativeMenuItem> actions,
    DeusNativeColorScheme colorScheme = DeusNativeColorScheme.system,
  }) async {
    final scheme = colorScheme == DeusNativeColorScheme.system
        ? _resolveColorScheme(context)
        : colorScheme.name;
    if (!DeusNativePlatformInfo.isIOS) {
      return showCupertinoModalPopup<String>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          title: title != null ? Text(title) : null,
          message: message != null ? Text(message) : null,
          actions: [
            for (final action in actions.where(
              (a) => a.role != DeusNativeActionStyle.cancel,
            ))
              CupertinoActionSheetAction(
                isDestructiveAction:
                    action.role == DeusNativeActionStyle.destructive,
                onPressed: action.enabled
                    ? () => Navigator.of(ctx).pop(action.id)
                    : () {},
                child: Text(action.title),
              ),
          ],
          cancelButton:
              actions
                  .where((a) => a.role == DeusNativeActionStyle.cancel)
                  .isNotEmpty
              ? CupertinoActionSheetAction(
                  onPressed: () {
                    final cancel = actions.firstWhere(
                      (a) => a.role == DeusNativeActionStyle.cancel,
                    );
                    Navigator.of(ctx).pop(cancel.id);
                  },
                  child: Text(
                    actions
                        .firstWhere(
                          (a) => a.role == DeusNativeActionStyle.cancel,
                        )
                        .title,
                  ),
                )
              : null,
        ),
      );
    }

    return _channel.invokeMethod<String>('showActionSheet', {
      'title': title,
      'message': message,
      'actions': actions.map((e) => e.toMap()).toList(),
      'colorScheme': scheme,
    });
  }

  /// Presents a native SwiftUI modal sheet via `UISheetPresentationController`
  /// with configurable detents and grabber indicator.
  ///
  /// Returns the action id tapped inside the sheet, or `null` when dismissed
  /// via swipe-to-dismiss or the close button.
  static Future<String?> showSheet(
    BuildContext context, {
    required String title,
    String? message,
    List<DeusNativeMenuItem> actions = const [],
    List<DeusNativeSheetDetent> detents = const [
      DeusNativeSheetDetent.medium,
      DeusNativeSheetDetent.large,
    ],
    bool showGrabber = true,
    DeusNativeColorScheme colorScheme = DeusNativeColorScheme.system,
  }) async {
    final scheme = colorScheme == DeusNativeColorScheme.system
        ? _resolveColorScheme(context)
        : colorScheme.name;
    if (!DeusNativePlatformInfo.isIOS) {
      return showActionSheet(
        context,
        title: title,
        message: message,
        actions: actions,
        colorScheme: colorScheme,
      );
    }

    return _channel.invokeMethod<String>('showSheet', {
      'title': title,
      'message': message,
      'actions': actions.map((e) => e.toMap()).toList(),
      'detents': detents.map((e) => e.name).toList(),
      'showGrabber': showGrabber,
      'colorScheme': scheme,
    });
  }

  /// Presents a native iOS popover (`UIModalPresentationStyle.popover`)
  /// anchored to a global screen rectangle.
  static Future<String?> showPopover(
    BuildContext context, {
    required String title,
    String? message,
    required Rect sourceRect,
    List<DeusNativeMenuItem> actions = const [],
    DeusNativePopoverArrowDirection arrowDirection =
        DeusNativePopoverArrowDirection.any,
    DeusNativeColorScheme colorScheme = DeusNativeColorScheme.system,
  }) async {
    final scheme = colorScheme == DeusNativeColorScheme.system
        ? _resolveColorScheme(context)
        : colorScheme.name;
    if (!DeusNativePlatformInfo.isIOS) {
      return showAlert(
        context,
        title: title,
        message: message,
        actions: actions.isNotEmpty
            ? actions
            : const [DeusNativeMenuItem(id: 'close', title: 'OK')],
        colorScheme: colorScheme,
      );
    }

    return _channel.invokeMethod<String>('showPopover', {
      'title': title,
      'message': message,
      'actions': actions.map((e) => e.toMap()).toList(),
      'arrowDirection': arrowDirection.name,
      'colorScheme': scheme,
      'sourceRect': {
        'x': sourceRect.left,
        'y': sourceRect.top,
        'width': sourceRect.width,
        'height': sourceRect.height,
      },
    });
  }
}

/// Convenience aliases matching the requested public API names.
abstract final class DeusNativeAlertDialog {
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? message,
    required List<DeusNativeMenuItem> actions,
  }) => DeusNativePresentations.showAlert(
    context,
    title: title,
    message: message,
    actions: actions,
  );
}

abstract final class DeusNativeActionSheet {
  static Future<String?> show(
    BuildContext context, {
    String? title,
    String? message,
    required List<DeusNativeMenuItem> actions,
  }) => DeusNativePresentations.showActionSheet(
    context,
    title: title,
    message: message,
    actions: actions,
  );
}

abstract final class DeusNativeSheet {
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? message,
    List<DeusNativeMenuItem> actions = const [],
    List<DeusNativeSheetDetent> detents = const [
      DeusNativeSheetDetent.medium,
      DeusNativeSheetDetent.large,
    ],
    bool showGrabber = true,
  }) => DeusNativePresentations.showSheet(
    context,
    title: title,
    message: message,
    actions: actions,
    detents: detents,
    showGrabber: showGrabber,
  );
}

abstract final class DeusNativePopover {
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? message,
    required Rect sourceRect,
    List<DeusNativeMenuItem> actions = const [],
    DeusNativePopoverArrowDirection arrowDirection =
        DeusNativePopoverArrowDirection.any,
  }) => DeusNativePresentations.showPopover(
    context,
    title: title,
    message: message,
    sourceRect: sourceRect,
    actions: actions,
    arrowDirection: arrowDirection,
  );
}
