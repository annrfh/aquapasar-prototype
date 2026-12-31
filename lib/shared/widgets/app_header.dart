import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';
import 'scallop_edge.dart';

/// Shared gradient header with optional back action, title, subtitle,
/// trailing slot, and seamless [ScallopEdge].
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.onBack,
    this.backLabel = 'Back',
    this.trailing,
    this.compact = false,
    this.showScallop = true,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final VoidCallback? onBack;
  final String backLabel;
  final Widget? trailing;
  final bool compact;
  final bool showScallop;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final topPad = (compact ? 18.0 : 24.0) + topInset;
    final bottomPad = compact ? 14.0 : 18.0;
    final titleStyle = (compact ? AppText.h1Compact : AppText.h1).copyWith(
      color: AppColors.surface,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: AppColors.tealHeaderGradient,
          ),
          padding: EdgeInsets.fromLTRB(
            AppMetrics.pagePaddingH,
            topPad,
            AppMetrics.pagePaddingH,
            bottomPad,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onBack != null) ...[
                _HeaderBackChip(label: backLabel, onPressed: onBack!),
                const SizedBox(height: 10),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (eyebrow != null) ...[
                          Text(
                            eyebrow!,
                            style: AppText.body.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(title, style: titleStyle),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: AppText.body.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ],
          ),
        ),
        if (showScallop) const ScallopEdge(),
      ],
    );
  }
}

class _HeaderBackChip extends StatelessWidget {
  const _HeaderBackChip({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backChipFill,
      borderRadius: BorderRadius.circular(AppMetrics.radiusChip),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppMetrics.radiusChip),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppMetrics.touchTargetMin,
            minWidth: AppMetrics.touchTargetMin,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: AppText.bodyBold.copyWith(color: AppColors.surface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
