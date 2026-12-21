import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Native SwiftUI `Slider` with native iOS haptic feedback on drag start,
/// step ticks, and min/max boundaries.
class DeusNativeSlider extends StatelessWidget {
  const DeusNativeSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onEditingChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.step,
    this.enabled = true,
    this.tint,
    this.height = 44,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool>? onEditingChanged;
  final double min;
  final double max;
  final double? step;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: CupertinoSlider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: tint,
          onChanged: enabled ? onChanged : null,
          onChangeStart: enabled ? (_) => onEditingChanged?.call(true) : null,
          onChangeEnd: enabled ? (_) => onEditingChanged?.call(false) : null,
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/slider',
        gestureRecognizers: const {
          Factory<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
          ),
        },
        params: {
          'value': value,
          'min': min,
          'max': max,
          'step': step,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onChanged':
              if (call.arguments is num) {
                onChanged((call.arguments as num).toDouble());
              }
            case 'onEditingChanged':
              if (call.arguments is bool) {
                onEditingChanged?.call(call.arguments as bool);
              }
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `Stepper`.
class DeusNativeStepper extends StatelessWidget {
  const DeusNativeStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = '',
    this.min = 0.0,
    this.max = 100.0,
    this.step = 1.0,
    this.enabled = true,
    this.height = 44,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final String label;
  final double min;
  final double max;
  final double step;
  final bool enabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(child: Text(label)),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: enabled && value - step >= min
                  ? () => onChanged(value - step)
                  : null,
              child: const Icon(CupertinoIcons.minus_circle),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: enabled && value + step <= max
                  ? () => onChanged(value + step)
                  : null,
              child: const Icon(CupertinoIcons.plus_circle),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/stepper',
        params: {
          'value': value,
          'label': label,
          'min': min,
          'max': max,
          'step': step,
          'enabled': enabled,
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is num) {
            onChanged((call.arguments as num).toDouble());
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `ColorPicker`.
class DeusNativeColorPicker extends StatelessWidget {
  const DeusNativeColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
    this.label = 'Color',
    this.supportsOpacity = true,
    this.enabled = true,
    this.height = 44,
  });

  final Color color;
  final ValueChanged<Color> onChanged;
  final String label;
  final bool supportsOpacity;
  final bool enabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: CupertinoColors.systemGrey3),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/color_picker',
        params: {
          'color': DeusNativeColorCodec.encode(color),
          'label': label,
          'supportsOpacity': supportsOpacity,
          'enabled': enabled,
        },
        onEvent: (call) async {
          if (call.method == 'onChanged') {
            final decoded = DeusNativeColorCodec.decode(call.arguments);
            if (decoded != null) onChanged(decoded);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `Gauge` (iOS 16+, falls back to `ProgressView` on iOS 15).
class DeusNativeGauge extends StatelessWidget {
  const DeusNativeGauge({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.label = '',
    this.currentValueLabel,
    this.style = DeusNativeGaugeStyle.linearCapacity,
    this.tint,
    this.height = 56,
  });

  final double value;
  final double min;
  final double max;
  final String label;
  final String? currentValueLabel;
  final DeusNativeGaugeStyle style;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      final progress = ((value - min) / (max - min)).clamp(0.0, 1.0);
      return SizedBox(
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label.isNotEmpty) Text(label),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 8,
                width: double.infinity,
                color: CupertinoColors.systemGrey5,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(color: tint ?? CupertinoColors.activeBlue),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/gauge',
        params: {
          'value': value,
          'min': min,
          'max': max,
          'label': label,
          'currentValueLabel': currentValueLabel,
          'style': style.name,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (_) async {},
      ),
    );
  }
}
