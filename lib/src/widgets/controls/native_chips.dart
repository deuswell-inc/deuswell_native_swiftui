import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Horizontal scrollable row of native SwiftUI Liquid Glass filter/selection
/// chips (`deusGlass(in: Capsule())` on iOS 26+, filled fallback on iOS 15–25).
class DeusNativeChipGroup extends StatelessWidget {
  const DeusNativeChipGroup({
    super.key,
    required this.items,
    required this.selectedIds,
    required this.onSelectionChanged,
    this.onDelete,
    this.multiSelect = false,
    this.tint,
    this.height = 50,
  });

  final List<DeusNativeChipItem> items;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onSelectionChanged;
  final ValueChanged<String>? onDelete;
  final bool multiSelect;
  final Color? tint;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            final selected = selectedIds.contains(item.id);
            return GestureDetector(
              onTap: item.enabled
                  ? () {
                      final next = List<String>.of(selectedIds);
                      if (multiSelect) {
                        if (selected) {
                          next.remove(item.id);
                        } else {
                          next.add(item.id);
                        }
                      } else {
                        next
                          ..clear()
                          ..add(item.id);
                      }
                      onSelectionChanged(next);
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? (tint ?? CupertinoColors.activeBlue)
                      : CupertinoColors.secondarySystemGroupedBackground
                          .resolveFrom(context),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? CupertinoColors.white
                        : CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return SizedBox(
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/chip_group',
        gestureRecognizers: const {
          Factory<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
          ),
        },
        params: {
          'items': items.map((e) => e.toMap()).toList(),
          'selectedIds': selectedIds,
          'multiSelect': multiSelect,
          'tint': DeusNativeColorCodec.encode(tint),
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onSelectionChanged':
              if (call.arguments is List) {
                onSelectionChanged(
                  (call.arguments as List).whereType<String>().toList(),
                );
              }
            case 'onDelete':
              if (call.arguments is String) {
                onDelete?.call(call.arguments as String);
              }
          }
        },
      ),
    );
  }
}
