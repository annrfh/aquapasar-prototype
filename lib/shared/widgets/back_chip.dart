import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';

/// Translucent pill back button used inside [AppHeader].
///
/// Enforces the minimum 48 dp touch target.
class BackChip extends StatelessWidget {
  const BackChip({super.key, this.label = 'Back', required this.onPressed});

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
