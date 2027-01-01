import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_text.dart';

enum AppButtonVariant { teal, coral, white, dangerText }

/// Primary AquaPasar pill button supporting teal, coral, white, and dangerText
/// variants, plus loading and disabled states.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.teal,
    this.loading = false,
    this.leading,
    this.expanded = true,
    this.pulsing = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final Widget? leading;
  final bool expanded;
  final bool pulsing;

  bool get _isInteractive => !loading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final gradient = switch (variant) {
      AppButtonVariant.teal => AppColors.tealGradient,
      AppButtonVariant.coral => AppColors.coralGradient,
      AppButtonVariant.white || AppButtonVariant.dangerText => null,
    };
    final bgColor = switch (variant) {
      AppButtonVariant.white ||
      AppButtonVariant.dangerText => AppColors.surface,
      AppButtonVariant.teal || AppButtonVariant.coral => null,
    };
    final fgColor = switch (variant) {
      AppButtonVariant.teal || AppButtonVariant.coral => AppColors.surface,
      AppButtonVariant.white => AppColors.tealEnd,
      AppButtonVariant.dangerText => AppColors.errorText,
    };

    final radius = BorderRadius.circular(AppMetrics.radiusButton);
    final isDisabled = onPressed == null;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppMetrics.heightButton,
        minWidth: AppMetrics.touchTargetMin,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                ),
              )
            else ...[
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.button.copyWith(color: fgColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final button = Opacity(
      opacity: isDisabled && !loading ? 0.55 : 1.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          gradient: gradient,
          borderRadius: radius,
          boxShadow: isDisabled ? const [] : AppMetrics.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: _PressScale(
              onPressed: _isInteractive ? onPressed : null,
              enabled: _isInteractive,
              borderRadius: radius,
              child: content,
            ),
          ),
        ),
      ),
    );

    final semanticButton = Semantics(
      button: true,
      enabled: _isInteractive,
      label: label,
      child: expanded
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
    return pulsing
        ? Pulsing(enabled: _isInteractive, child: semanticButton)
        : semanticButton;
  }
}

class _PressScale extends StatefulWidget {
  const _PressScale({
    required this.onPressed,
    required this.enabled,
    required this.borderRadius,
    required this.child,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void setPressed(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final animate = widget.enabled && AppMotion.isEnabled(context);
    return AnimatedScale(
      scale: animate && _pressed ? 0.97 : 1,
      duration: animate ? AppMotion.pressDuration : Duration.zero,
      curve: Curves.easeOut,
      child: InkWell(
        onTap: widget.onPressed,
        onHighlightChanged: (highlighted) {
          if (widget.enabled) setPressed(highlighted);
        },
        borderRadius: widget.borderRadius,
        child: widget.child,
      ),
    );
  }
}
