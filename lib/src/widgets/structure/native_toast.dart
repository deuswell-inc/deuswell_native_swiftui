import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Semantic style of a [DeusNativeToast] (drives the default SF Symbol and
/// accent color).
enum DeusNativeToastStyle { info, success, warning, error }

/// Vertical placement of a [DeusNativeToast].
enum DeusNativeToastPosition { top, bottom }

/// Floating Liquid Glass snackbar / toast.
///
/// Renders a real native SwiftUI `.glassEffect` capsule (iOS 26+, filled
/// material fallback on iOS 15–25) inside an [Overlay], slides in from the
/// bottom, auto-dismisses, supports an optional action button and swipe-down
/// to dismiss. Only one toast is visible at a time; showing a new one replaces
/// the current one.
class DeusNativeToast {
  DeusNativeToast._();

  static const double height = 56;

  static OverlayEntry? _entry;
  static GlobalKey<_DeusToastOverlayState>? _key;
  static Timer? _timer;

  /// Shows a floating Liquid Glass toast.
  ///
  /// Defaults to [DeusNativeToastPosition.top] right below the status bar /
  /// Dynamic Island. Pass [gradientColors] to render a vibrant gradient glass
  /// capsule (white icon, message and action label).
  static void show(
    BuildContext context, {
    required String message,
    String? systemImage,
    DeusNativeToastStyle style = DeusNativeToastStyle.info,
    DeusNativeToastPosition position = DeusNativeToastPosition.top,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
    double topOffset = 8,
    double bottomOffset = 88,
    Color? tint,
    List<Color>? gradientColors,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _removeImmediately();

    final key = GlobalKey<_DeusToastOverlayState>();
    final padding = MediaQuery.paddingOf(context);
    final edgeOffset = position == DeusNativeToastPosition.top
        ? padding.top + topOffset
        : padding.bottom + bottomOffset;
    final entry = OverlayEntry(
      builder: (_) => _DeusToastOverlay(
        key: key,
        message: message,
        systemImage: systemImage,
        style: style,
        position: position,
        actionLabel: actionLabel,
        tint: tint,
        gradientColors: gradientColors,
        edgeOffset: edgeOffset,
        onAction: () {
          onAction?.call();
          dismiss();
        },
        onDismissRequested: dismiss,
      ),
    );
    _key = key;
    _entry = entry;
    overlay.insert(entry);

    _timer = Timer(duration, dismiss);
  }

  /// Dismisses the current toast with its exit animation.
  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    final key = _key;
    final entry = _entry;
    if (key == null || entry == null) return;
    _key = null;
    _entry = null;
    final state = key.currentState;
    if (state == null) {
      entry.remove();
      return;
    }
    unawaited(state.animateOut().whenComplete(entry.remove));
  }

  static void _removeImmediately() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
    _key = null;
  }
}

class _DeusToastOverlay extends StatefulWidget {
  const _DeusToastOverlay({
    super.key,
    required this.message,
    required this.style,
    required this.position,
    required this.edgeOffset,
    required this.onAction,
    required this.onDismissRequested,
    this.systemImage,
    this.actionLabel,
    this.tint,
    this.gradientColors,
  });

  final String message;
  final String? systemImage;
  final DeusNativeToastStyle style;
  final DeusNativeToastPosition position;
  final String? actionLabel;
  final Color? tint;
  final List<Color>? gradientColors;
  final double edgeOffset;
  final VoidCallback onAction;
  final VoidCallback onDismissRequested;

  @override
  State<_DeusToastOverlay> createState() => _DeusToastOverlayState();
}

class _DeusToastOverlayState extends State<_DeusToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    reverseDuration: const Duration(milliseconds: 240),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
  }

  Future<void> animateOut() async {
    if (!mounted) return;
    await _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTop = widget.position == DeusNativeToastPosition.top;
    return Positioned(
      left: 16,
      right: 16,
      top: isTop ? widget.edgeOffset : null,
      bottom: isTop ? null : widget.edgeOffset,
      height: DeusNativeToast.height,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) {
          final t = _curve.value;
          return Opacity(
            opacity: _controller.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - t) * (isTop ? -36 : 36)),
              child: Transform.scale(
                scale: 0.92 + 0.08 * t,
                alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
                child: child,
              ),
            ),
          );
        },
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      final hasGradient =
          widget.gradientColors != null && widget.gradientColors!.length >= 2;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: hasGradient
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.gradientColors!,
                )
              : null,
          color: hasGradient
              ? null
              : CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
          borderRadius: BorderRadius.circular(DeusNativeToast.height),
        ),
        child: Row(
          children: [
            Expanded(
              child: DefaultTextStyle(
                style: TextStyle(
                  fontSize: 15,
                  color: hasGradient
                      ? CupertinoColors.white
                      : CupertinoColors.label.resolveFrom(context),
                ),
                child: Text(widget.message, maxLines: 2),
              ),
            ),
            if (widget.actionLabel != null)
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: widget.onAction,
                child: Text(
                  widget.actionLabel!,
                  style: TextStyle(
                    color: hasGradient ? CupertinoColors.white : null,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return DeusNativeViewHost(
      viewType: 'deuswell_native_swiftui/toast',
      gestureRecognizers: const {
        Factory<VerticalDragGestureRecognizer>(
          VerticalDragGestureRecognizer.new,
        ),
        Factory<TapGestureRecognizer>(TapGestureRecognizer.new),
      },
      params: {
        'message': widget.message,
        'systemImage': widget.systemImage,
        'style': widget.style.name,
        'position': widget.position.name,
        'actionLabel': widget.actionLabel,
        'tint': DeusNativeColorCodec.encode(widget.tint),
        if (widget.gradientColors != null && widget.gradientColors!.isNotEmpty)
          'gradientColors': widget.gradientColors!
              .map(DeusNativeColorCodec.encode)
              .toList(),
      },
      onEvent: (call) async {
        switch (call.method) {
          case 'onAction':
            widget.onAction();
          case 'onDismiss':
            widget.onDismissRequested();
        }
      },
    );
  }
}
