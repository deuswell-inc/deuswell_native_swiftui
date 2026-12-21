import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_color.dart';
import 'package:deuswell_native_swiftui/src/models/native_styles.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';
import 'package:flutter/services.dart';

/// Native SwiftUI `TextField` / `SecureField`.
class DeusNativeTextField extends StatefulWidget {
  const DeusNativeTextField({
    super.key,
    required this.text,
    required this.onChanged,
    this.onSubmitted,
    this.onFocusChanged,
    this.placeholder = '',
    this.style = DeusNativeTextFieldStyle.roundedBorder,
    this.isSecure = false,
    this.enabled = true,
    this.autofocus = false,
    this.autocorrection = true,
    this.keyboardType = DeusNativeKeyboardType.defaultType,
    this.submitLabel = DeusNativeSubmitLabel.done,
    this.height = 44,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<bool>? onFocusChanged;
  final String placeholder;
  final DeusNativeTextFieldStyle style;
  final bool isSecure;
  final bool enabled;
  final bool autofocus;
  final bool autocorrection;
  final DeusNativeKeyboardType keyboardType;
  final DeusNativeSubmitLabel submitLabel;
  final double height;

  @override
  State<DeusNativeTextField> createState() => DeusNativeTextFieldState();
}

class DeusNativeTextFieldState extends State<DeusNativeTextField> {
  MethodChannel? _channel;
  TextEditingController? _fallbackController;

  /// Requests native keyboard focus on the underlying SwiftUI field.
  Future<void> focus() async {
    await _channel?.invokeMethod<void>('focus');
  }

  /// Dismisses native keyboard focus on the underlying SwiftUI field.
  Future<void> unfocus() async {
    await _channel?.invokeMethod<void>('unfocus');
  }

  @override
  void initState() {
    super.initState();
    if (!DeusNativePlatformInfo.isIOS) {
      _fallbackController = TextEditingController(text: widget.text);
    }
  }

  @override
  void didUpdateWidget(covariant DeusNativeTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ctrl = _fallbackController;
    if (ctrl != null && ctrl.text != widget.text) {
      ctrl.text = widget.text;
    }
  }

  @override
  void dispose() {
    _fallbackController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: widget.height,
        child: CupertinoTextField(
          controller: _fallbackController,
          placeholder: widget.placeholder,
          obscureText: widget.isSecure,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          autocorrect: widget.autocorrection,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/text_field',
        params: {
          'text': widget.text,
          'placeholder': widget.placeholder,
          'style': widget.style.name,
          'isSecure': widget.isSecure,
          'enabled': widget.enabled,
          'autofocus': widget.autofocus,
          'autocorrection': widget.autocorrection,
          'keyboardType': widget.keyboardType.name,
          'submitLabel': widget.submitLabel.name,
        },
        onChannelReady: (channel) => _channel = channel,
        onEvent: (call) async {
          switch (call.method) {
            case 'onChanged':
              if (call.arguments is String) {
                widget.onChanged(call.arguments as String);
              }
            case 'onSubmitted':
              if (call.arguments is String) {
                widget.onSubmitted?.call(call.arguments as String);
              }
            case 'onFocusChanged':
              if (call.arguments is bool) {
                widget.onFocusChanged?.call(call.arguments as bool);
              }
          }
        },
      ),
    );
  }
}

/// Native SwiftUI `TextEditor` (multiline text input).
class DeusNativeTextEditor extends StatefulWidget {
  const DeusNativeTextEditor({
    super.key,
    required this.text,
    required this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.height = 120,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool readOnly;
  final double height;

  @override
  State<DeusNativeTextEditor> createState() => _DeusNativeTextEditorState();
}

class _DeusNativeTextEditorState extends State<DeusNativeTextEditor> {
  TextEditingController? _fallbackController;

  @override
  void initState() {
    super.initState();
    if (!DeusNativePlatformInfo.isIOS) {
      _fallbackController = TextEditingController(text: widget.text);
    }
  }

  @override
  void didUpdateWidget(covariant DeusNativeTextEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ctrl = _fallbackController;
    if (ctrl != null && ctrl.text != widget.text) {
      ctrl.text = widget.text;
    }
  }

  @override
  void dispose() {
    _fallbackController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: widget.height,
        child: CupertinoTextField(
          controller: _fallbackController,
          maxLines: null,
          expands: true,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          textAlignVertical: TextAlignVertical.top,
          onChanged: widget.onChanged,
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/text_editor',
        params: {
          'text': widget.text,
          'enabled': widget.enabled,
          'readOnly': widget.readOnly,
        },
        onEvent: (call) async {
          if (call.method == 'onChanged' && call.arguments is String) {
            widget.onChanged(call.arguments as String);
          }
        },
      ),
    );
  }
}

/// Native SwiftUI circular `ProgressView`.
class DeusNativeActivityIndicator extends StatelessWidget {
  const DeusNativeActivityIndicator({
    super.key,
    this.label,
    this.controlSize = DeusNativeControlSize.regular,
    this.tint,
    this.animating = true,
    this.height = 48,
    this.width,
  });

  final String? label;
  final DeusNativeControlSize controlSize;
  final Color? tint;
  final bool animating;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width ?? (label != null && label!.isNotEmpty ? 120 : 48);
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoActivityIndicator(animating: animating, color: tint),
            if (label != null && label!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(label!),
            ],
          ],
        ),
      );
    }

    return SizedBox(
      width: effectiveWidth,
      height: height,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/activity_indicator',
        params: {
          'label': label,
          'controlSize': controlSize.name,
          'tint': DeusNativeColorCodec.encode(tint),
          'animating': animating,
        },
        onEvent: (_) async {},
      ),
    );
  }
}

/// Native SwiftUI SF Symbol (`Image(systemName:)`).
class DeusNativeSymbolImage extends StatelessWidget {
  const DeusNativeSymbolImage({
    super.key,
    required this.systemName,
    this.size = 24,
    this.color,
    this.renderingMode = DeusNativeSymbolRenderingMode.monochrome,
  });

  final String systemName;
  final double size;
  final Color? color;
  final DeusNativeSymbolRenderingMode renderingMode;

  @override
  Widget build(BuildContext context) {
    final box = size + 12;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        width: box,
        height: box,
        child: Icon(CupertinoIcons.star_fill, size: size, color: color),
      );
    }

    return SizedBox(
      width: box,
      height: box,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/symbol_image',
        params: {
          'systemName': systemName,
          'size': size,
          'color': DeusNativeColorCodec.encode(color),
          'renderingMode': renderingMode.name,
        },
        onEvent: (_) async {},
      ),
    );
  }
}

/// Native SwiftUI animated SF Symbol (`.symbolEffect` on iOS 17+).
class DeusNativeAnimatedSymbol extends StatelessWidget {
  const DeusNativeAnimatedSymbol({
    super.key,
    required this.systemName,
    this.size = 28,
    this.color,
    this.effect = DeusNativeSymbolEffect.bounce,
    this.trigger = 0,
    this.active = true,
  });

  final String systemName;
  final double size;
  final Color? color;
  final DeusNativeSymbolEffect effect;
  final int trigger;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final box = size + 16;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        width: box,
        height: box,
        child: Icon(CupertinoIcons.bell_fill, size: size, color: color),
      );
    }

    return SizedBox(
      width: box,
      height: box,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/animated_symbol',
        params: {
          'systemName': systemName,
          'size': size,
          'color': DeusNativeColorCodec.encode(color),
          'effect': effect.name,
          'trigger': trigger,
          'active': active,
        },
        onEvent: (_) async {},
      ),
    );
  }
}
