import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_presentations.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Native SwiftUI `Menu` (pull-down popup menu).
class DeusNativePopupMenu extends StatelessWidget {
  const DeusNativePopupMenu({
    super.key,
    required this.label,
    required this.items,
    required this.onSelected,
    this.systemImage,
    this.enabled = true,
    this.tint,
    this.height = 44,
  });

  final String label;
  final List<DeusNativeMenuItem> items;
  final ValueChanged<String> onSelected;
  final String? systemImage;
  final bool enabled;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: CupertinoButton(
          onPressed: enabled
              ? () async {
                  final id = await DeusNativeActionSheet.show(
                    context,
                    title: label,
                    actions: items,
                  );
                  if (id != null) onSelected(id);
                }
              : null,
          child: Text(label),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/popup_menu',
        params: {
          'label': label,
          'systemImage': systemImage,
          'items': items.map((e) => e.toMap()).toList(),
          'enabled': enabled,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          if (call.method == 'onSelected' && call.arguments is String) {
            onSelected(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI card row with an attached `.contextMenu` on long-press.
class DeusNativeContextMenu extends StatelessWidget {
  const DeusNativeContextMenu({
    super.key,
    required this.label,
    required this.items,
    required this.onSelected,
    this.subtitle,
    this.systemImage,
    this.enabled = true,
    this.height = 64,
  });

  final String label;
  final String? subtitle;
  final String? systemImage;
  final List<DeusNativeMenuItem> items;
  final ValueChanged<String> onSelected;
  final bool enabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return GestureDetector(
        onLongPress: enabled
            ? () async {
                final id = await DeusNativeActionSheet.show(
                  context,
                  title: label,
                  actions: items,
                );
                if (id != null) onSelected(id);
              }
            : null,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              const Icon(CupertinoIcons.ellipsis_circle),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/context_menu',
        gestureRecognizers: const {
          Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
          Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
        },
        params: {
          'label': label,
          'subtitle': subtitle,
          'systemImage': systemImage,
          'items': items.map((e) => e.toMap()).toList(),
          'enabled': enabled,
        },
        onEvent: (call) async {
          if (call.method == 'onSelected' && call.arguments is String) {
            onSelected(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `List`.
class DeusNativeList extends StatelessWidget {
  const DeusNativeList({
    super.key,
    required this.items,
    required this.onTap,
    this.sectionTitle,
    this.style = DeusNativeListStyle.insetGrouped,
    this.height = 240,
  });

  final List<DeusNativeListItem> items;
  final ValueChanged<String> onTap;
  final String? sectionTitle;
  final DeusNativeListStyle style;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => Container(
            height: 0.5,
            color: CupertinoColors.separator,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return CupertinoListTile(
              title: Text(item.title),
              subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
              additionalInfo:
                  item.trailingText != null ? Text(item.trailingText!) : null,
              trailing: item.showDisclosure
                  ? const CupertinoListTileChevron()
                  : null,
              onTap: () => onTap(item.id),
            );
          },
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/list',
        params: {
          'items': items.map((e) => e.toMap()).toList(),
          'style': style.name,
          'sectionTitle': sectionTitle,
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
