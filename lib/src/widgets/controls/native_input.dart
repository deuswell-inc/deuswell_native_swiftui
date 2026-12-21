import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';

/// Visual variant for the standalone [DeusNativeInput] component.
enum DeusNativeInputVariant {
  /// Sleek Apple-sized (`44pt`) Liquid Glass capsule input with optional
  /// leading SF Symbol and trailing send/action button.
  pill,

  /// Sleek `44pt` Liquid Glass search bar with magnifying glass & clear button.
  search,

  /// Standard single-line rounded native SwiftUI input.
  textField,

  /// Multiline Liquid Glass text area with placeholder support.
  textArea,

  /// Secure password field with native show/hide eye toggle.
  password,
}

/// Standalone native SwiftUI input component supporting multiple variants
/// (`pill`, `search`, `textField`, `textArea`, `password`).
class DeusNativeInput extends StatefulWidget {
  const DeusNativeInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.onSubmitted,
    this.variant = DeusNativeInputVariant.pill,
    this.placeholder = 'Écrire un message...',
    this.leadingSystemImage,
    this.trailingSystemImage,
    this.enabled = true,
    this.height,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final DeusNativeInputVariant variant;
  final String placeholder;
  final String? leadingSystemImage;
  final String? trailingSystemImage;
  final bool enabled;
  final double? height;

  @override
  State<DeusNativeInput> createState() => _DeusNativeInputState();
}

class _DeusNativeInputState extends State<DeusNativeInput> {
  TextEditingController? _fallbackCtrl;

  @override
  void initState() {
    super.initState();
    if (!DeusNativePlatformInfo.isIOS) {
      _fallbackCtrl = TextEditingController(text: widget.value);
    }
  }

  @override
  void didUpdateWidget(covariant DeusNativeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ctrl = _fallbackCtrl;
    if (ctrl != null && ctrl.text != widget.value) {
      ctrl.text = widget.value;
    }
  }

  @override
  void dispose() {
    _fallbackCtrl?.dispose();
    super.dispose();
  }

  double get _defaultHeight {
    switch (widget.variant) {
      case DeusNativeInputVariant.textArea:
        return 116;
      case DeusNativeInputVariant.pill:
      case DeusNativeInputVariant.search:
      case DeusNativeInputVariant.textField:
      case DeusNativeInputVariant.password:
        return 44;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = widget.height ?? _defaultHeight;
    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: effectiveHeight,
        child: CupertinoTextField(
          controller: _fallbackCtrl,
          placeholder: widget.placeholder,
          obscureText: widget.variant == DeusNativeInputVariant.password,
          maxLines: widget.variant == DeusNativeInputVariant.textArea ? null : 1,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
        ),
      );
    }

    return SizedBox(
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/input',
        params: {
          'value': widget.value,
          'variant': widget.variant.name,
          'placeholder': widget.placeholder,
          'leadingSystemImage': widget.leadingSystemImage,
          'trailingSystemImage': widget.trailingSystemImage,
          'enabled': widget.enabled,
        },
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
          }
        },
      ),
    );
  }
}
