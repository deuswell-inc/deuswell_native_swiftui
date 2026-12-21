import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Floating Liquid Glass 3×3 quick-action menu panel (inspired by modern iOS
/// launcher overlays) with hint pill, long-press edit mode, and prompt bar.
class DeusNativeQuickActionOverlay extends StatelessWidget {
  const DeusNativeQuickActionOverlay({
    super.key,
    required this.items,
    required this.onItemTap,
    this.availableItems = const [],
    this.maxItems = 9,
    this.onItemsSaved,
    this.onPromptSubmit,
    this.onDismiss,
    this.hintText = 'Maintenez appuyé pour modifier',
    this.promptPlaceholder = 'Posez votre question...',
    this.showHint = true,
  });

  final List<DeusNativeQuickActionItem> items;
  final List<DeusNativeQuickActionItem> availableItems;
  final int maxItems;
  final ValueChanged<String> onItemTap;
  final ValueChanged<List<String>>? onItemsSaved;
  final ValueChanged<String>? onPromptSubmit;
  final VoidCallback? onDismiss;
  final String hintText;
  final String promptPlaceholder;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in items)
                CupertinoButton(
                  onPressed: () => onItemTap(item.id),
                  child: Text(item.title),
                ),
            ],
          ),
        ),
      );
    }

    return DeusNativeViewHost(
      viewType: 'deuswell_native_swiftui/quick_action_overlay',
      gestureRecognizers: const {
        Factory<LongPressGestureRecognizer>(LongPressGestureRecognizer.new),
        Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
      },
      params: {
        'items': items.map((e) => e.toMap()).toList(),
        'availableItems': availableItems.map((e) => e.toMap()).toList(),
        'maxItems': maxItems,
        'hintText': hintText,
        'showHint': showHint,
        'promptPlaceholder': promptPlaceholder,
      },
      onEvent: (call) async {
        switch (call.method) {
          case 'onItemTap':
            if (call.arguments is String) {
              onItemTap(call.arguments as String);
            }
          case 'onItemsSaved':
            if (call.arguments is List) {
              final ids = (call.arguments as List).whereType<String>().toList();
              onItemsSaved?.call(ids);
            }
          case 'onPromptSubmit':
            if (call.arguments is String) {
              onPromptSubmit?.call(call.arguments as String);
            }
          case 'onDismiss':
            onDismiss?.call();
        }
      },
    );
  }
}
