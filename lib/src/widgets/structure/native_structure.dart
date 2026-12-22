import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Native SwiftUI grouped card container (`.regularMaterial` background).
///
/// Note: Apple does not expose a standalone `Card` control in SwiftUI; this
/// widget uses native SwiftUI composition (material, continuous corner radius,
/// hairline border, SF Symbol badge, and Dynamic Type typography).
class DeusNativeCard extends StatelessWidget {
  const DeusNativeCard({
    super.key,
    required this.title,
    this.subtitle,
    this.systemImage,
    this.cornerRadius = 16,
    this.onTap,
    this.height = 84,
  });

  final String title;
  final String? subtitle;
  final String? systemImage;
  final double cornerRadius;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground,
            borderRadius: BorderRadius.circular(cornerRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (subtitle != null) Text(subtitle!),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/card',
        params: {
          'title': title,
          'subtitle': subtitle,
          'systemImage': systemImage,
          'cornerRadius': cornerRadius,
        },
        onEvent: (call) async {
          if (call.method == 'onTap') onTap?.call();
        },
      ),
    );
  }
}

/// Reusable iOS 26+ Liquid Glass backing container for any Flutter [child].
///
/// Renders a real native SwiftUI `.glassEffect` rounded surface behind [child]
/// on iOS 26+ (and a clean filled material surface with hairline border on
/// iOS 15–25), giving Flutter text, code blocks, and controls the exact same
/// glass contour and Light/Dark adaptation as `DeusNativeChipGroup` and
/// `DeusNativeAIComposer`.
class DeusNativeGlassCard extends StatelessWidget {
  const DeusNativeGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.cornerRadius = 18,
    this.tint,
    this.interactive = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double cornerRadius;
  final Color? tint;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
            context,
          ),
          borderRadius: BorderRadius.circular(cornerRadius),
          border: Border.all(
            color: CupertinoColors.separator
                .resolveFrom(context)
                .withValues(alpha: 0.35),
            width: 0.5,
          ),
        ),
        child: child,
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DeusNativeViewHost(
              viewType: 'deuswell_native_swiftui/glass_surface',
              params: {
                'cornerRadius': cornerRadius,
                'tint': DeusNativeColorCodec.encode(tint),
                'interactive': interactive,
              },
              onEvent: _ignoreGlassEvent,
            ),
          ),
        ),
        Padding(padding: padding, child: child),
      ],
    );
  }

  static Future<Object?> _ignoreGlassEvent(Object? _) async => null;
}

/// Real UIKit `UINavigationBar` exposed to Flutter.
class DeusNativeNavigationBar extends StatelessWidget {
  const DeusNativeNavigationBar({
    super.key,
    required this.title,
    this.largeTitle = false,
    this.leadingActions = const [],
    this.trailingActions = const [],
    this.onAction,
    this.tint,
    this.height,
  });

  final String title;
  final bool largeTitle;
  final List<DeusNativeBarAction> leadingActions;
  final List<DeusNativeBarAction> trailingActions;
  final ValueChanged<String>? onAction;
  final Color? tint;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? (largeTitle ? 96 : 54);
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: effectiveHeight,
        child: CupertinoNavigationBar(middle: Text(title)),
      );
    }

    return SizedBox(
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/navigation_bar',
        params: {
          'title': title,
          'largeTitle': largeTitle,
          'leadingActions': leadingActions.map((e) => e.toMap()).toList(),
          'trailingActions': trailingActions.map((e) => e.toMap()).toList(),
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onAction' && call.arguments is String) {
            onAction?.call(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native iOS tab bar with selectable visual style:
/// - [DeusNativeTabBarStyle.standard]: real UIKit `UITabBar`.
/// - [DeusNativeTabBarStyle.withSearchButton]: floating Liquid Glass pill with a
///   detached circular search button on the right (iOS 26+ `.glassEffect`).
/// - [DeusNativeTabBarStyle.withAccessory]: floating Liquid Glass pill with a
///   mini-player / accessory bar directly above it.
class DeusNativeTabBar extends StatelessWidget {
  const DeusNativeTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.style = DeusNativeTabBarStyle.standard,
    this.accessory,
    this.onAccessoryTap,
    this.onAccessorySkip15,
    this.onAccessorySubmit,
    this.onSearchTap,
    this.searchSystemImage = 'magnifyingglass',
    this.minimized = false,
    this.tint,
    this.height,
  });

  final List<DeusNativeTabItem> items;
  final int selectedIndex;
  final void Function(int index, String id) onSelected;
  final DeusNativeTabBarStyle style;
  final DeusNativeTabAccessory? accessory;
  final VoidCallback? onAccessoryTap;
  final VoidCallback? onAccessorySkip15;
  final ValueChanged<String>? onAccessorySubmit;
  final VoidCallback? onSearchTap;
  final String searchSystemImage;
  final bool minimized;
  final Color? tint;
  final double? height;

  DeusNativeTabBar _copyWithMinimized(bool nextMinimized) => DeusNativeTabBar(
    key: key,
    items: items,
    selectedIndex: selectedIndex,
    onSelected: onSelected,
    style: style,
    accessory: accessory,
    onAccessoryTap: onAccessoryTap,
    onAccessorySkip15: onAccessorySkip15,
    onAccessorySubmit: onAccessorySubmit,
    onSearchTap: onSearchTap,
    searchSystemImage: searchSystemImage,
    minimized: nextMinimized,
    tint: tint,
    height: height,
  );

  double get _defaultHeight {
    switch (style) {
      case DeusNativeTabBarStyle.withAccessory:
      case DeusNativeTabBarStyle.withAccessoryAndSearch:
        return 134;
      case DeusNativeTabBarStyle.withSearchButton:
        return 72;
      case DeusNativeTabBarStyle.compactPill:
        return 60;
      case DeusNativeTabBarStyle.standard:
        return 66;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? _defaultHeight;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: effectiveHeight,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => onSelected(i, items[i].id),
                  child: Text(
                    items[i].title,
                    style: TextStyle(
                      fontWeight: i == selectedIndex
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return SizedBox(
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/liquid_tab_bar',
        gestureRecognizers: const {
          Factory<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
          ),
          Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
        },
        params: {
          'items': items.map((e) => e.toMap()).toList(),
          'selectedIndex': selectedIndex,
          'style': style.name,
          'searchSystemImage': searchSystemImage,
          'minimized': minimized,
          'accessory': accessory?.toMap(),
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onSelected':
              if (call.arguments is Map) {
                final map = call.arguments as Map;
                final idx = map['index'];
                final id = map['id'];
                if (idx is int && id is String) {
                  onSelected(idx, id);
                }
              }
            case 'onSearchTap':
              onSearchTap?.call();
            case 'onAccessoryTap':
              onAccessoryTap?.call();
            case 'onAccessorySkip15':
              onAccessorySkip15?.call();
            case 'onAccessorySubmit':
              if (call.arguments is String) {
                onAccessorySubmit?.call(call.arguments as String);
              }
          }
        },
      ),
    );
  }
}

/// Self-contained SwiftUI `NavigationStack` (iOS 16+) / `NavigationView` (iOS 15).
///
/// Designed for hosting an isolated native master-detail navigation flow inside
/// a Flutter screen without hijacking Flutter's global `Navigator`.
class DeusNativeNavigationStack extends StatelessWidget {
  const DeusNativeNavigationStack({
    super.key,
    required this.title,
    required this.items,
    required this.onSelect,
    this.height = 280,
  });

  final String title;
  final List<DeusNativeListItem> items;
  final ValueChanged<String> onSelect;
  final double height;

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
            trailing: const CupertinoListTileChevron(),
            onTap: () => onSelect(items[index].id),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/navigation_stack',
        params: {'title': title, 'items': items.map((e) => e.toMap()).toList()},
        onEvent: (call) async {
          if (call.method == 'onSelect' && call.arguments is String) {
            onSelect(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Structural scaffold combining a native [DeusNativeNavigationBar], a Flutter
/// [body], and an optional native [DeusNativeTabBar].
///
/// By default (`extendBodyBehindBars: true`), the [body] scrolls directly
/// behind the floating Liquid Glass navigation bar and tab bar — matching the
/// native iOS 26/27 Scroll Edge layout. The [MediaQuery] top/bottom padding is
/// automatically increased so scrollable lists rest clear of both bars.
class DeusNativeScaffold extends StatefulWidget {
  const DeusNativeScaffold({
    super.key,
    this.navigationBar,
    required this.body,
    this.tabBar,
    this.backgroundColor,
    this.extendBodyBehindBars = true,
    this.minimizeTabBarOnScroll = true,
    this.onTabBarMinimizedChanged,
    this.scrollEdgeEffect = true,
  });

  final DeusNativeNavigationBar? navigationBar;
  final Widget body;
  final DeusNativeTabBar? tabBar;
  final Color? backgroundColor;
  final bool extendBodyBehindBars;
  final bool minimizeTabBarOnScroll;
  final ValueChanged<bool>? onTabBarMinimizedChanged;

  /// When `true` (default), renders a native UIKit `UIVisualEffectView` soft
  /// Scroll Edge Effect wash behind both the floating navigation bar and tab bar.
  final bool scrollEdgeEffect;

  @override
  State<DeusNativeScaffold> createState() => _DeusNativeScaffoldState();
}

class _DeusNativeScaffoldState extends State<DeusNativeScaffold> {
  bool _minimized = false;
  double _topEdgeOpacity = 0.0;

  bool _handleScroll(ScrollUpdateNotification notification) {
    if (widget.scrollEdgeEffect) {
      final pixels = notification.metrics.pixels;
      final nextOpacity = ((pixels - 2.0) / 28.0).clamp(0.0, 1.0);
      if ((nextOpacity - _topEdgeOpacity).abs() > 0.02 ||
          (nextOpacity == 0.0 && _topEdgeOpacity != 0.0) ||
          (nextOpacity == 1.0 && _topEdgeOpacity != 1.0)) {
        setState(() => _topEdgeOpacity = nextOpacity);
      }
    }
    if (!widget.minimizeTabBarOnScroll || widget.tabBar == null) return false;
    final delta = notification.scrollDelta ?? 0;
    final pixels = notification.metrics.pixels;
    if (pixels <= 8) {
      if (_minimized) {
        setState(() => _minimized = false);
        widget.onTabBarMinimizedChanged?.call(false);
      }
    } else if (delta > 3 && pixels > 24 && !_minimized) {
      setState(() => _minimized = true);
      widget.onTabBarMinimizedChanged?.call(true);
    } else if (delta < -3 && _minimized) {
      setState(() => _minimized = false);
      widget.onTabBarMinimizedChanged?.call(false);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bg =
        widget.backgroundColor ??
        CupertinoColors.systemGroupedBackground.resolveFrom(context);
    final tabBar = widget.tabBar;
    final effectiveTabBar = tabBar?._copyWithMinimized(
      _minimized || tabBar.minimized,
    );

    if (!widget.extendBodyBehindBars) {
      return CupertinoPageScaffold(
        backgroundColor: bg,
        child: SafeArea(
          child: Column(
            children: [
              ?widget.navigationBar,
              Expanded(child: widget.body),
              ?effectiveTabBar,
            ],
          ),
        ),
      );
    }

    final mq = MediaQuery.of(context);
    final navHeight = widget.navigationBar == null
        ? 0.0
        : (widget.navigationBar!.height ??
              (widget.navigationBar!.largeTitle ? 96.0 : 54.0));
    final tabHeight = effectiveTabBar == null
        ? 0.0
        : (effectiveTabBar.height ?? effectiveTabBar._defaultHeight);

    final bodyWithInsets = NotificationListener<ScrollUpdateNotification>(
      onNotification: _handleScroll,
      child: MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(
            top: mq.padding.top + navHeight,
            bottom: mq.padding.bottom + tabHeight,
          ),
        ),
        child: widget.body,
      ),
    );

    return CupertinoPageScaffold(
      backgroundColor: bg,
      child: Stack(
        children: [
          Positioned.fill(child: bodyWithInsets),
          if (widget.scrollEdgeEffect &&
              DeusNativePlatformInfo.isIOS &&
              widget.navigationBar != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: mq.padding.top + navHeight + 22,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: _topEdgeOpacity,
                  child: const DeusNativeViewHost(
                    viewType: 'deuswell_native_swiftui/scroll_edge',
                    params: {'edge': 'top'},
                    onEvent: _ignoreEdgeEvent,
                  ),
                ),
              ),
            ),
          if (widget.scrollEdgeEffect &&
              DeusNativePlatformInfo.isIOS &&
              effectiveTabBar != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: mq.padding.bottom +
                  _bottomScrollEdgeHeight(effectiveTabBar, tabHeight),
              child: const IgnorePointer(
                child: DeusNativeViewHost(
                  viewType: 'deuswell_native_swiftui/scroll_edge',
                  params: {'edge': 'bottom'},
                  onEvent: _ignoreEdgeEvent,
                ),
              ),
            ),
          if (widget.navigationBar != null)
            Positioned(
              top: mq.padding.top,
              left: 0,
              right: 0,
              child: widget.navigationBar!,
            ),
          if (effectiveTabBar != null)
            Positioned(
              bottom: mq.padding.bottom,
              left: 0,
              right: 0,
              child: effectiveTabBar,
            ),
        ],
      ),
    );
  }

  static double _bottomScrollEdgeHeight(
    DeusNativeTabBar tabBar,
    double tabHeight,
  ) {
    final hasAccessory =
        tabBar.style == DeusNativeTabBarStyle.withAccessory ||
            tabBar.style == DeusNativeTabBarStyle.withAccessoryAndSearch;
    if (tabBar.minimized) {
      return hasAccessory ? 78.0 : 84.0;
    }
    return hasAccessory ? tabHeight + 18.0 : tabHeight + 20.0;
  }

  static Future<Object?> _ignoreEdgeEvent(Object? _) async => null;
}
