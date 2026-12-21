import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:deuswell_native_swiftui/src/models/native_items.dart';
import 'package:deuswell_native_swiftui/src/platform/native_platform_info.dart';
import 'package:deuswell_native_swiftui/src/platform/native_view_host.dart';

/// Native SwiftUI AI chat composer with optional Pro/upgrade banner header,
/// 3-line multiline input, attach `+` button, mode pill/menu (e.g. `Adaptatif`),
/// mic button with subtle circular background, and circular send arrow.
class DeusNativeAIComposer extends StatefulWidget {
  const DeusNativeAIComposer({
    super.key,
    required this.onSend,
    this.placeholder = 'Posez votre question...',
    this.modeLabel = 'Adaptatif',
    this.modeOptions = const [],
    this.onModeSelected,
    this.showUpgradeBanner = false,
    this.bannerTitle = 'Poursuivez la conversation',
    this.bannerActionLabel = 'Découvrir Pro',
    this.enabled = true,
    this.onAttachTap,
    this.onModeTap,
    this.onMicTap,
    this.onBannerAction,
    this.height,
  });

  final ValueChanged<String> onSend;
  final String placeholder;
  final String modeLabel;

  /// Optional menu items displayed when tapping the mode pill (e.g. `Adaptatif`).
  /// When empty, tapping the pill fires [onModeTap] as a simple button.
  final List<DeusNativeMenuItem> modeOptions;
  final ValueChanged<String>? onModeSelected;

  /// When `true`, displays the gradient header banner above the input card.
  final bool showUpgradeBanner;
  final String bannerTitle;
  final String bannerActionLabel;

  final bool enabled;
  final VoidCallback? onAttachTap;
  final VoidCallback? onModeTap;
  final VoidCallback? onMicTap;
  final VoidCallback? onBannerAction;
  final double? height;

  @override
  State<DeusNativeAIComposer> createState() => _DeusNativeAIComposerState();
}

class _DeusNativeAIComposerState extends State<DeusNativeAIComposer> {
  final TextEditingController _fallbackCtrl = TextEditingController();
  int _lineCount = 1;

  @override
  void dispose() {
    _fallbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extraLines = (_lineCount - 1).clamp(0, 3);
    final baseHeight = widget.showUpgradeBanner ? 156.0 : 112.0;
    final effectiveHeight = widget.height ?? (baseHeight + extraLines * 22.0);

    if (!DeusNativePlatformInfo.isIOS) {
      return SizedBox(
        height: effectiveHeight,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground
                .resolveFrom(context),
            borderRadius: BorderRadius.circular(22),
          ),
          child: CupertinoTextField(
            controller: _fallbackCtrl,
            placeholder: widget.placeholder,
            enabled: widget.enabled,
            onSubmitted: (v) {
              if (v.trim().isNotEmpty) {
                widget.onSend(v.trim());
                _fallbackCtrl.clear();
              }
            },
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      height: effectiveHeight,
      child: DeusNativeViewHost(
        viewType: 'deuswell_native_swiftui/ai_composer',
        params: {
          'placeholder': widget.placeholder,
          'modeLabel': widget.modeLabel,
          'modeOptions': widget.modeOptions.map((e) => e.toMap()).toList(),
          'showUpgradeBanner': widget.showUpgradeBanner,
          'bannerTitle': widget.bannerTitle,
          'bannerActionLabel': widget.bannerActionLabel,
          'enabled': widget.enabled,
        },
        onEvent: (call) async {
          switch (call.method) {
            case 'onSend':
              if (call.arguments is String) {
                widget.onSend(call.arguments as String);
              }
            case 'onLineCountChanged':
              if (call.arguments is int && call.arguments != _lineCount) {
                setState(() => _lineCount = call.arguments as int);
              }
            case 'onAttachTap':
              widget.onAttachTap?.call();
            case 'onModeTap':
              widget.onModeTap?.call();
            case 'onModeSelected':
              if (call.arguments is String) {
                widget.onModeSelected?.call(call.arguments as String);
              }
            case 'onMicTap':
              widget.onMicTap?.call();
            case 'onBannerAction':
              widget.onBannerAction?.call();
          }
        },
      ),
    );
  }
}
