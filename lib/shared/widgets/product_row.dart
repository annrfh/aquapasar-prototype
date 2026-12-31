import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';
import 'app_card.dart';
import 'product_art.dart';

/// Reusable produce row displaying product art, title, subtitle, optional
/// badge, and trailing price or action label.
class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.artKey,
    this.isFish = false,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.badge,
    this.onTap,
    this.dimmed = false,
  });

  final String artKey;
  final bool isFish;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? badge;
  final VoidCallback? onTap;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.tileMint,
            borderRadius: BorderRadius.circular(AppMetrics.radiusInput),
          ),
          padding: const EdgeInsets.all(6),
          child: ProductArt(
            artKey: artKey,
            isFish: isFish,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppText.h2.copyWith(fontSize: 18)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppText.body.copyWith(
                    color: AppColors.mutedInk,
                    fontSize: 14,
                  ),
                ),
              ],
              if (badge != null) ...[const SizedBox(height: 6), badge!],
            ],
          ),
        ),
        if (trailingText != null) ...[
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 112),
              child: Text(
                trailingText!,
                textAlign: TextAlign.right,
                style: AppText.bodyBold.copyWith(
                  color: AppColors.tealEnd,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return AppCard(
      onTap: onTap,
      child: Opacity(opacity: dimmed ? 0.6 : 1.0, child: row),
    );
  }
}
