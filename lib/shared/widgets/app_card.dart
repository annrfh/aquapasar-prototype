import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';

/// Rounded AquaPasar surface card with optional gradient, border, shadow,
/// and tap callback.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.gradient,
    this.radius = AppMetrics.radiusCard,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.border,
    this.shadows = AppMetrics.cardShadow,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final EdgeInsetsGeometry padding;
  final BoxBorder? border;
  final List<BoxShadow> shadows;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    Widget content = Padding(padding: padding, child: child);

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppMetrics.touchTargetMin,
              minHeight: AppMetrics.touchTargetMin,
            ),
            child: content,
          ),
        ),
      );
    }

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: border,
        boxShadow: shadows,
      ),
      child: ClipRRect(borderRadius: borderRadius, child: content),
    );

    if (semanticLabel != null) {
      return Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: decorated,
      );
    }

    return decorated;
  }
}
