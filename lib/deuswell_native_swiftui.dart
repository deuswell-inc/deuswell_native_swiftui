/// Reusable Flutter plugin exposing genuine iOS SwiftUI and UIKit controls
/// rendered via `UIHostingController`, `UiKitView`, and per-view
/// `MethodChannel`s.
library;

// Models & serialization
export 'package:deuswell_native_swiftui/src/models/native_color.dart';
export 'package:deuswell_native_swiftui/src/models/native_date.dart';
export 'package:deuswell_native_swiftui/src/models/native_items.dart';
export 'package:deuswell_native_swiftui/src/models/native_styles.dart';

// Platform & imperative presentations
export 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
export 'package:deuswell_native_swiftui/src/platform/native_presentations.dart';
export 'package:deuswell_native_swiftui/src/platform/native_sheet_route.dart';
export 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';

// Controls
export 'package:deuswell_native_swiftui/src/widgets/controls/native_ai_composer.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_chips.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_controls_basic.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_input.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_menus_list.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_numeric.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_pickers.dart';
export 'package:deuswell_native_swiftui/src/widgets/controls/native_text_media.dart';

// Structure & navigation
export 'package:deuswell_native_swiftui/src/widgets/structure/native_advanced_nav.dart';
export 'package:deuswell_native_swiftui/src/widgets/structure/native_quick_action.dart';
export 'package:deuswell_native_swiftui/src/widgets/structure/native_sidebar.dart';
export 'package:deuswell_native_swiftui/src/widgets/structure/native_structure.dart';
export 'package:deuswell_native_swiftui/src/widgets/structure/native_toast.dart';
