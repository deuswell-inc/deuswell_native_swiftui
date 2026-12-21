import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';

/// Native SwiftUI `Button` rendered via `UIHostingController`.
///
/// Falls back to a [CupertinoButton] on non-iOS platforms.
class DeusNativeButton extends StatelessWidget {
  const DeusNativeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.systemImage,
    this.style = DeusNativeButtonStyle.filled,
    this.controlSize = DeusNativeControlSize.regular,
    this.enabled = true,
    this.tint,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? systemImage;
  final DeusNativeButtonStyle style;
  final DeusNativeControlSize controlSize;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onPressed != null;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: CupertinoButton(
          onPressed: isEnabled ? onPressed : null,
          color: style == DeusNativeButtonStyle.filled
              ? (tint ?? CupertinoColors.activeBlue)
              : style == DeusNativeButtonStyle.destructive
                  ? CupertinoColors.systemRed
                  : null,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/button',
        params: {
          'label': label,
          'systemImage': systemImage,
          'style': style.name,
          'controlSize': controlSize.name,
          'enabled': isEnabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onPressed' && isEnabled) {
            onPressed?.call();
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `Toggle` (switch style).
class DeusNativeSwitch extends StatelessWidget {
  const DeusNativeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
    this.tint,
    this.height = 44,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: Row(
          children: [
            if (label != null) Expanded(child: Text(label!)),
            CupertinoSwitch(
              value: value,
              activeTrackColor: tint,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/switch',
        params: {
          'value': value,
          'label': label,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is bool) {
            onChanged(call.arguments as bool);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI checkbox composition using SF Symbols (`checkmark.square.fill` / `square`).
class DeusNativeCheckbox extends StatelessWidget {
  const DeusNativeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = '',
    this.enabled = true,
    this.tint,
    this.height = 44,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: GestureDetector(
          onTap: enabled ? () => onChanged(!value) : null,
          child: Row(
            children: [
              Icon(
                value
                    ? CupertinoIcons.checkmark_square_fill
                    : CupertinoIcons.square,
                color: value
                    ? (tint ?? CupertinoColors.activeBlue)
                    : CupertinoColors.systemGrey,
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(child: Text(label)),
              ],
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/checkbox',
        params: {
          'value': value,
          'label': label,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is bool) {
            onChanged(call.arguments as bool);
          }
        },
      ),
    );
  }
}
