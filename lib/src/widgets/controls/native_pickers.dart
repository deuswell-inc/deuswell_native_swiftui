import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_date.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Native SwiftUI `Picker` with `.segmented` style.
class DeusNativeSegmentedControl extends StatelessWidget {
  const DeusNativeSegmentedControl({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.enabled = true,
    this.tint,
    this.height = 44,
  });

  final List<DeusNativePickerOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: CupertinoSlidingSegmentedControl<String>(
          groupValue: options.any((o) => o.id == selectedId)
              ? selectedId
              : (options.isNotEmpty ? options.first.id : null),
          children: {
            for (final opt in options) opt.id: Text(opt.label),
          },
          onValueChanged: (value) {
            if (enabled && value != null) onChanged(value);
          },
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/segmented_control',
        gestureRecognizers: const {
          Factory<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
          ),
          Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
        },
        params: {
          'options': options.map((o) => o.toMap()).toList(),
          'selectedId': selectedId,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is String) {
            onChanged(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `Picker` (`.menu`, `.wheel`, `.inline`, `.segmented`).
class DeusNativePicker extends StatelessWidget {
  const DeusNativePicker({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.label = '',
    this.style = DeusNativePickerStyle.menu,
    this.enabled = true,
    this.tint,
    this.height,
  });

  final List<DeusNativePickerOption> options;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final String label;
  final DeusNativePickerStyle style;
  final bool enabled;
  final Color? tint;
  final double? height;

  double get _defaultHeight {
    switch (style) {
      case DeusNativePickerStyle.wheel:
        return 160;
      case DeusNativePickerStyle.inline:
        return 200;
      case DeusNativePickerStyle.menu:
      case DeusNativePickerStyle.segmented:
        return 44;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? _defaultHeight;
    if (!DeusNativePlatformInfo.isIOS) {
      final selectedLabel = options
          .where((o) => o.id == selectedId)
          .map((o) => o.label)
          .firstOrNull;
      return SizedBox(
        height: effectiveHeight,
        child: Row(
          children: [
            if (label.isNotEmpty) Expanded(child: Text(label)),
            Text(selectedLabel ?? selectedId),
          ],
        ),
      );
    }

    return SizedBox(
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/picker',
        params: {
          'options': options.map((o) => o.toMap()).toList(),
          'selectedId': selectedId,
          'label': label,
          'style': style.name,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is String) {
            onChanged(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `DatePicker`.
class DeusNativeDatePicker extends StatelessWidget {
  const DeusNativeDatePicker({
    super.key,
    required this.selectedDate,
    required this.onChanged,
    this.label = '',
    this.minDate,
    this.maxDate,
    this.mode = DeusNativeDatePickerMode.date,
    this.style = DeusNativeDatePickerStyle.compact,
    this.enabled = true,
    this.tint,
    this.height,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onChanged;
  final String label;
  final DateTime? minDate;
  final DateTime? maxDate;
  final DeusNativeDatePickerMode mode;
  final DeusNativeDatePickerStyle style;
  final bool enabled;
  final Color? tint;
  final double? height;

  double get _defaultHeight {
    switch (style) {
      case DeusNativeDatePickerStyle.wheel:
        return 190;
      case DeusNativeDatePickerStyle.graphical:
        return 340;
      case DeusNativeDatePickerStyle.compact:
        return 48;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? _defaultHeight;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: effectiveHeight,
        child: CupertinoDatePicker(
          initialDateTime: selectedDate,
          minimumDate: minDate,
          maximumDate: maxDate,
          mode: mode == DeusNativeDatePickerMode.time
              ? CupertinoDatePickerMode.time
              : mode == DeusNativeDatePickerMode.dateAndTime
                  ? CupertinoDatePickerMode.dateAndTime
                  : CupertinoDatePickerMode.date,
          onDateTimeChanged: enabled ? onChanged : (_) {},
        ),
      );
    }

    return SizedBox(
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/date_picker',
        params: {
          'selectedDate': DeusNativeDateCodec.encodeTimestamp(selectedDate),
          'minDate': DeusNativeDateCodec.encodeTimestamp(minDate),
          'maxDate': DeusNativeDateCodec.encodeTimestamp(maxDate),
          'label': label,
          'mode': mode.name,
          'style': style.name,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged') {
            final decoded = DeusNativeDateCodec.decodeTimestamp(call.arguments);
            if (decoded != null) onChanged(decoded);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `MultiDatePicker` (iOS 16+).
///
/// Dates are serialized as local `yyyy-MM-dd` calendar strings to prevent
/// day-shift bugs across timezones.
class DeusNativeMultiDatePicker extends StatelessWidget {
  const DeusNativeMultiDatePicker({
    super.key,
    required this.selectedDates,
    required this.onChanged,
    this.label = 'Select dates',
    this.enabled = true,
    this.tint,
    this.height = 350,
  });

  final List<DateTime> selectedDates;
  final ValueChanged<List<DateTime>> onChanged;
  final String label;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: 48,
        child: Center(
          child: Text(
            'DeusNativeMultiDatePicker requires iOS 16+ (${selectedDates.length} selected)',
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/multi_date_picker',
        params: {
          'selectedDates': DeusNativeDateCodec.encodeDays(selectedDates),
          'label': label,
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onChanged') {
            onChanged(DeusNativeDateCodec.decodeDays(call.arguments));
          }
        },
      ),
    );
  }
}
