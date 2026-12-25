import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Item displayed inside a [DeusNativeSidebar].
class DeusNativeSidebarItem {
  const DeusNativeSidebarItem({
    required this.id,
    required this.title,
    required this.systemImage,
    this.badge,
    this.section,
  });

  final String id;
  final String title;
  final String systemImage;
  final String? badge;
  final String? section;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'systemImage': systemImage,
        'badge': badge,
        'section': section,
      };
}

/// Native SwiftUI sidebar (`.listStyle(.sidebar)`) designed for iPad and
/// tablets, with Liquid Glass chrome on iOS 26+ and a material fallback on
/// iOS 15–25.
///
/// Supports grouped sections, SF Symbols, badges, and an optional inline
/// search field.
class DeusNativeSidebar extends StatelessWidget {
  const DeusNativeSidebar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    this.title = '',
    this.showSearch = false,
    this.searchPlaceholder = 'Rechercher',
    this.searchText = '',
    this.onSearchChanged,
    this.collapsible = true,
    this.isCollapsed = false,
    this.onCollapsedChanged,
    this.tint,
    this.width = 260,
    this.height,
  });

  final List<DeusNativeSidebarItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final String title;
  final bool showSearch;
  final String searchPlaceholder;
  final String searchText;
  final ValueChanged<String>? onSearchChanged;
  final bool collapsible;
  final bool isCollapsed;
  final ValueChanged<bool>? onCollapsedChanged;
  final Color? tint;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        width: width,
        height: height,
        child: Container(
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground
                .resolveFrom(context),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              for (final item in items)
                CupertinoListTile(
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.id == selectedId
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: item.badge != null ? Text(item.badge!) : null,
                  onTap: () => onSelected(item.id),
                ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/sidebar',
        gestureRecognizers: const {
          Factory<VerticalDragGestureRecognizer>(
            VerticalDragGestureRecognizer.new,
          ),
          Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
        },
        params: {
          'title': title,
          'items': items.map((e) => e.toMap()).toList(),
          'selectedId': selectedId,
          'showSearch': showSearch,
          'searchPlaceholder': searchPlaceholder,
          'searchText': searchText,
          'collapsible': collapsible,
          'isCollapsed': isCollapsed,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onSelected':
              if (call.arguments is String) {
                onSelected(call.arguments as String);
              }
            case 'onSearchChanged':
              if (call.arguments is String) {
                onSearchChanged?.call(call.arguments as String);
              }
            case 'onCollapsedChanged':
              if (call.arguments is bool) {
                onCollapsedChanged?.call(call.arguments as bool);
              }
          }
        },
      ),
    );
  }
}
