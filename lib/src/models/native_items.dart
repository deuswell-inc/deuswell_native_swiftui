import 'dart:typed_data';

import 'package:deuswell_native_swiftui/src/models/native_styles.dart';

/// Represents an item inside [DeusNativePopupMenu], [DeusNativeContextMenu], or
/// [DeusNativeAlertDialog]/[DeusNativeActionSheet].
class DeusNativeMenuItem {
  const DeusNativeMenuItem({
    required this.id,
    required this.title,
    this.systemImage,
    this.role = DeusNativeActionStyle.defaultStyle,
    this.enabled = true,
    this.children = const [],
  });

  final String id;
  final String title;
  final String? systemImage;
  final DeusNativeActionStyle role;
  final bool enabled;

  /// Optional submenu items ("menu inside menu") rendered as a nested SwiftUI `Menu`.
  final List<DeusNativeMenuItem> children;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'systemImage': systemImage,
        'role': role.name,
        'enabled': enabled,
        if (children.isNotEmpty)
          'children': children.map((c) => c.toMap()).toList(),
      };
}

/// Represents a selectable option for [DeusNativePicker] and [DeusNativeSegmentedControl].
class DeusNativePickerOption {
  const DeusNativePickerOption({
    required this.id,
    required this.label,
    this.systemImage,
  });

  final String id;
  final String label;
  final String? systemImage;

  Map<String, Object?> toMap() => {
        'id': id,
        'label': label,
        'systemImage': systemImage,
      };
}

/// Represents a row inside [DeusNativeList] or [DeusNativeNavigationStack].
class DeusNativeListItem {
  const DeusNativeListItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.systemImage,
    this.showDisclosure = true,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final String? systemImage;
  final bool showDisclosure;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'trailingText': trailingText,
        'systemImage': systemImage,
        'showDisclosure': showDisclosure,
      };
}

/// Represents an item inside [DeusNativeTabBar].
class DeusNativeTabItem {
  const DeusNativeTabItem({
    required this.id,
    required this.title,
    required this.systemImage,
    this.badge,
  });

  final String id;
  final String title;
  final String systemImage;
  final String? badge;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'systemImage': systemImage,
        'badge': badge,
      };
}

/// Represents a button inside [DeusNativeNavigationBar].
class DeusNativeBarAction {
  const DeusNativeBarAction({
    required this.id,
    this.title,
    this.systemImage,
    this.enabled = true,
  });

  final String id;
  final String? title;
  final String? systemImage;
  final bool enabled;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'systemImage': systemImage,
        'enabled': enabled,
      };
}

/// Represents an item inside [DeusNativeChipGroup].
class DeusNativeChipItem {
  const DeusNativeChipItem({
    required this.id,
    required this.label,
    this.systemImage,
    this.deletable = false,
    this.enabled = true,
  });

  final String id;
  final String label;
  final String? systemImage;
  final bool deletable;
  final bool enabled;

  Map<String, Object?> toMap() => {
        'id': id,
        'label': label,
        'systemImage': systemImage,
        'deletable': deletable,
        'enabled': enabled,
      };
}

/// Represents a button inside [DeusNativeSymbolGroup].
class DeusNativeSymbolGroupItem {
  const DeusNativeSymbolGroupItem({
    required this.id,
    required this.systemImage,
    this.label,
    this.role = DeusNativeActionStyle.defaultStyle,
    this.selected = false,
    this.enabled = true,
  });

  final String id;
  final String systemImage;
  final String? label;
  final DeusNativeActionStyle role;
  final bool selected;
  final bool enabled;

  Map<String, Object?> toMap() => {
        'id': id,
        'systemImage': systemImage,
        'label': label,
        'role': role.name,
        'selected': selected,
        'enabled': enabled,
      };
}

/// Represents an action tile inside [DeusNativeQuickActionOverlay] (3×3 Liquid Glass grid).
class DeusNativeQuickActionItem {
  const DeusNativeQuickActionItem({
    required this.id,
    required this.title,
    this.systemImage = 'sparkles',
    this.imageBytes,
    this.highlighted = false,
  });

  final String id;
  final String title;
  final String systemImage;

  /// Optional custom image bytes (PNG/JPEG/WebP) rendered inside the circular
  /// tile instead of [systemImage].
  final Uint8List? imageBytes;

  final bool highlighted;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'systemImage': systemImage,
        if (imageBytes != null) 'imageBytes': imageBytes,
        'highlighted': highlighted,
      };
}

/// Accessory bar displayed directly above [DeusNativeTabBar] when using
/// `DeusNativeTabBarStyle.withAccessory` (e.g. a Now Playing mini-player).
class DeusNativeTabAccessory {
  const DeusNativeTabAccessory({
    required this.title,
    this.subtitle,
    this.systemImage = 'music.note',
    this.imageBytes,
    this.trailingSystemImage,
    this.showSkip15 = true,
    this.isInput = false,
    this.placeholder,
  });

  final String title;
  final String? subtitle;
  final String systemImage;

  /// Optional circular artwork/avatar image bytes (PNG/JPEG/WebP) displayed
  /// instead of [systemImage].
  final Uint8List? imageBytes;

  final String? trailingSystemImage;

  /// Shows a `goforward.15` (+15s) skip button next to the play/pause icon.
  final bool showSkip15;

  /// When `true`, renders an Apple-sized (`44pt`) inline native `TextField`
  /// inside the floating accessory capsule above the tab bar.
  final bool isInput;

  /// Placeholder text used when [isInput] is `true`.
  final String? placeholder;

  Map<String, Object?> toMap() => {
        'title': title,
        'subtitle': subtitle,
        'systemImage': systemImage,
        if (imageBytes != null) 'imageBytes': imageBytes,
        'trailingSystemImage': trailingSystemImage,
        'showSkip15': showSkip15,
        'isInput': isInput,
        if (placeholder != null) 'placeholder': placeholder,
      };
}
