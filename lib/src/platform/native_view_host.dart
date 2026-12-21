import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Callback invoked when the native iOS view sends an event back to Dart.
typedef DeusNativeEventHandler = Future<dynamic> Function(MethodCall call);

/// Reusable host widget that wraps a `UiKitView`, manages a dedicated
/// per-instance [MethodChannel], synchronizes updated properties cleanly on
/// [didUpdateWidget], and disposes the handler to prevent memory leaks.
class DeusNativeViewHost extends StatefulWidget {
  const DeusNativeViewHost({
    super.key,
    required this.viewType,
    required this.params,
    required this.onEvent,
    this.gestureRecognizers,
    this.hitTestBehavior = PlatformViewHitTestBehavior.opaque,
    this.onChannelReady,
  });

  /// Registered platform view factory identifier (e.g. `deuswell_native_swiftui/button`).
  final String viewType;

  /// Serialized parameters sent on creation and on every subsequent update.
  final Map<String, Object?> params;

  /// Handler for events emitted by SwiftUI/UIKit.
  final DeusNativeEventHandler onEvent;

  /// Optional gesture recognizers forwarded to the underlying [UiKitView].
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  /// Hit test behavior for the platform view.
  final PlatformViewHitTestBehavior hitTestBehavior;

  /// Optional callback invoked once the per-view [MethodChannel] is ready.
  final ValueChanged<MethodChannel>? onChannelReady;

  @override
  State<DeusNativeViewHost> createState() => _DeusNativeViewHostState();
}

class _DeusNativeViewHostState extends State<DeusNativeViewHost> {
  MethodChannel? _channel;
  Map<String, Object?>? _lastSentParams;

  Map<String, Object?> _resolvedParams(BuildContext context) {
    final brightness = CupertinoTheme.maybeBrightnessOf(context) ??
        MediaQuery.maybePlatformBrightnessOf(context);
    final merged = Map<String, Object?>.of(widget.params);
    merged.putIfAbsent(
      'colorScheme',
      () => brightness == Brightness.dark ? 'dark' : 'light',
    );
    return merged;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIfChanged();
  }

  @override
  void didUpdateWidget(covariant DeusNativeViewHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIfChanged();
  }

  void _syncIfChanged() {
    final channel = _channel;
    if (channel == null) return;
    final current = _resolvedParams(context);
    if (!_deepEquals(current, _lastSentParams)) {
      _lastSentParams = current;
      unawaited(
        channel.invokeMethod<void>('update', current).catchError((Object error) {
          if (kDebugMode) {
            debugPrint('DeusNativeViewHost(${widget.viewType}) update failed: $error');
          }
        }),
      );
    }
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    _channel = null;
    super.dispose();
  }

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('${widget.viewType}_$viewId');
    _channel?.setMethodCallHandler(null);
    _channel = channel;
    channel.setMethodCallHandler(widget.onEvent);
    _lastSentParams = _resolvedParams(context);
    widget.onChannelReady?.call(channel);
  }

  @override
  Widget build(BuildContext context) {
    final view = UiKitView(
      viewType: widget.viewType,
      creationParams: _resolvedParams(context),
      creationParamsCodec: const StandardMessageCodec(),
      gestureRecognizers: widget.gestureRecognizers ?? const {},
      hitTestBehavior: widget.hitTestBehavior,
      onPlatformViewCreated: _onPlatformViewCreated,
    );

    // Guard against unbounded constraints (e.g. placing a platform view inside
    // a Row/Wrap without Expanded or explicit width), which otherwise causes
    // CoreAnimation to crash with CALayerInvalidGeometry (width = inf).
    return LayoutBuilder(
      builder: (context, constraints) {
        final needsFiniteWidth = !constraints.hasBoundedWidth;
        final needsFiniteHeight = !constraints.hasBoundedHeight;
        if (!needsFiniteWidth && !needsFiniteHeight) {
          return view;
        }
        return SizedBox(
          width: needsFiniteWidth ? 120 : null,
          height: needsFiniteHeight ? 44 : null,
          child: view,
        );
      },
    );
  }

  static bool _deepEquals(Object? a, Object? b) {
    if (identical(a, b)) return true;
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key) || !_deepEquals(a[key], b[key])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_deepEquals(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }
}
