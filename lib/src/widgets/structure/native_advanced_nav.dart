import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Native SwiftUI grouped SF Symbol capsule (toolbar / icon cluster).
///
/// Uses `.ultraThinMaterial` capsule chrome with hairline border and native
/// SF Symbols, matching modern iOS grouped toolbar icon clusters.
class DeusNativeSymbolGroup extends StatelessWidget {
  const DeusNativeSymbolGroup({
    super.key,
    required this.items,
    required this.onTap,
    this.tint,
    this.compact = false,
    this.height = 50,
  });

  final List<DeusNativeSymbolGroupItem> items;
  final ValueChanged<String> onTap;
  final Color? tint;
  final bool compact;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                onPressed: item.enabled ? () => onTap(item.id) : null,
                child: Text(item.label ?? item.id),
              ),
          ],
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/symbol_group',
        gestureRecognizers: const {
          Factory<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
          ),
          Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
        },
        params: {
          'items': items.map((e) => e.toMap()).toList(),
          'tint': DeusNativeColorCodec.encode(tint),
          'compact': compact,
        },
        onEvent: (call) async {
          if (call.method == 'onTap' && call.arguments is String) {
            onTap(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `NavigationStack` with collapsing Large Title, integrated
/// `.searchable` search bar, grouped toolbar actions, and native iOS Scroll
/// Edge Effect (`.scrollEdgeEffectStyle` on iOS 26+, `toolbarBackground` on
/// iOS 16–25).
class DeusNativeScrollNavigationView extends StatelessWidget {
  const DeusNativeScrollNavigationView({
    super.key,
    required this.title,
    required this.items,
    required this.onItemTap,
    this.searchText = '',
    this.searchPlaceholder = 'Search',
    this.onSearchChanged,
    this.trailingActions = const [],
    this.onToolbarAction,
    this.scrollEdgeStyle = DeusNativeScrollEdgeStyle.soft,
    this.showSearchBar = true,
    this.showBackButton = false,
    this.onBack,
    this.tint,
    this.height,
  });

  final String title;
  final List<DeusNativeListItem> items;
  final ValueChanged<String> onItemTap;
  final String searchText;
  final String searchPlaceholder;
  final ValueChanged<String>? onSearchChanged;
  final List<DeusNativeBarAction> trailingActions;
  final ValueChanged<String>? onToolbarAction;
  final DeusNativeScrollEdgeStyle scrollEdgeStyle;
  final bool showSearchBar;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Color? tint;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => CupertinoListTile(
            title: Text(items[index].title),
            subtitle: items[index].subtitle != null
                ? Text(items[index].subtitle!)
                : null,
            onTap: () => onItemTap(items[index].id),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/scroll_navigation_view',
        gestureRecognizers: const {
          Factory<VerticalDragGestureRecognizer>(VerticalDragGestureRecognizer.new),
          Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
        },
        params: {
          'title': title,
          'searchPlaceholder': searchPlaceholder,
          'searchText': searchText,
          'items': items.map((e) => e.toMap()).toList(),
          'trailingActions': trailingActions.map((e) => e.toMap()).toList(),
          'scrollEdgeStyle': scrollEdgeStyle.name,
          'showSearchBar': showSearchBar,
          'showBackButton': showBackButton,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onItemTap':
              if (call.arguments is String) {
                onItemTap(call.arguments as String);
              }
            case 'onSearchChanged':
              if (call.arguments is String) {
                onSearchChanged?.call(call.arguments as String);
              }
            case 'onToolbarAction':
              if (call.arguments is String) {
                onToolbarAction?.call(call.arguments as String);
              }
            case 'onBack':
              onBack?.call();
          }
        },
      ),
    );
  }
}
