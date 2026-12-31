import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

enum StatusChipTone { success, error, warning, teal, neutral }

/// Compact pill badge used to display order and stock statuses.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusChipTone.neutral,
    this.showDot = false,
  });

  final String label;
  final StatusChipTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (tone) {
      StatusChipTone.success => AppColors.successChip,
      StatusChipTone.error => AppColors.errorChip,
      StatusChipTone.warning => AppColors.warningChip,
      StatusChipTone.teal => AppColors.softTeal,
      StatusChipTone.neutral => AppColors.borderSoft,
    };
    final fgColor = switch (tone) {
      StatusChipTone.success => AppColors.successInk,
      StatusChipTone.error => AppColors.errorText,
      StatusChipTone.warning => AppColors.warningInk,
      StatusChipTone.teal => AppColors.tealEnd,
      StatusChipTone.neutral => AppColors.ink,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDot) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: fgColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: AppText.bodyBold.copyWith(color: fgColor, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
