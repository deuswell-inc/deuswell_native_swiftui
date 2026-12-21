/// Common enums and style definitions shared by native SwiftUI widgets.
library;

/// Visual style for [DeusNativeButton].
enum DeusNativeButtonStyle {
  plain,
  bordered,
  filled,
  tinted,
  destructive,
  borderless,
}

/// Control size mapped to SwiftUI `.controlSize`.
enum DeusNativeControlSize {
  mini,
  small,
  regular,
  large,
}

/// Style for [DeusNativeGauge].
enum DeusNativeGaugeStyle {
  linearCapacity,
  linear,
  circularCapacity,
  circular,
}

/// Presentation style for [DeusNativePicker].
enum DeusNativePickerStyle {
  menu,
  wheel,
  inline,
  segmented,
}

/// Mode for [DeusNativeDatePicker].
enum DeusNativeDatePickerMode {
  date,
  time,
  dateAndTime,
}

/// Display style for [DeusNativeDatePicker].
enum DeusNativeDatePickerStyle {
  compact,
  wheel,
  graphical,
}

/// Style for [DeusNativeTextField].
enum DeusNativeTextFieldStyle {
  roundedBorder,
  plain,
}

/// Keyboard type mapped to UIKit `UIKeyboardType`.
enum DeusNativeKeyboardType {
  defaultType,
  emailAddress,
  numberPad,
  decimalPad,
  phonePad,
  url,
}

/// Return key type mapped to SwiftUI `SubmitLabel`.
enum DeusNativeSubmitLabel {
  done,
  go,
  next,
  search,
  send,
  returnKey,
}

/// Rendering mode for SF Symbols.
enum DeusNativeSymbolRenderingMode {
  monochrome,
  hierarchical,
  palette,
  multicolor,
}

/// Animation effect for [DeusNativeAnimatedSymbol] (iOS 17+).
enum DeusNativeSymbolEffect {
  bounce,
  pulse,
  variableColor,
  scale,
}

/// Style for [DeusNativeList].
enum DeusNativeListStyle {
  insetGrouped,
  grouped,
  plain,
  inset,
}

/// Style for [NativeAlertAction] and [NativeSheetAction].
enum DeusNativeActionStyle {
  defaultStyle,
  cancel,
  destructive,
}

/// Detent height for [DeusNativeSheet] (iOS 15+ `UISheetPresentationController`).
enum DeusNativeSheetDetent {
  medium,
  large,
}

/// Arrow direction for [DeusNativePopover].
enum DeusNativePopoverArrowDirection {
  any,
  up,
  down,
  left,
  right,
}

/// Appearance override passed to native SwiftUI/UIKit views.
enum DeusNativeColorScheme {
  system,
  light,
  dark,
}

/// Scroll edge effect style for [DeusNativeScrollNavigationView]
/// (uses native `.scrollEdgeEffectStyle` on iOS 26+ and `scrollEdgeAppearance`
/// on earlier iOS versions).
enum DeusNativeScrollEdgeStyle {
  automatic,
  soft,
  hard,
}

/// Visual layout style for [DeusNativeTabBar].
enum DeusNativeTabBarStyle {
  /// Standard native UIKit `UITabBar` (floating Liquid Glass pill on iOS 26+).
  standard,

  /// Floating Liquid Glass pill with a detached circular search button on the right.
  withSearchButton,

  /// Floating Liquid Glass pill with a mini-player / accessory bar directly above it.
  /// Minimizes on scroll to `[active tab circle] [player]`.
  withAccessory,

  /// Floating Liquid Glass pill + detached circular search button on the right
  /// + mini-player / accessory bar directly above.
  /// Minimizes on scroll to `[active tab circle] [player center] [search circle]`.
  withAccessoryAndSearch,

  /// Slim icon-only floating Liquid Glass pill (no text labels).
  compactPill,
}
