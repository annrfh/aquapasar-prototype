import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';

/// Option descriptor for [ChoiceChipRow].
class ChoiceChipOption<T> {
  const ChoiceChipOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Equal-width row of selectable pill chips (48 dp minimum height) matching
/// the mockup's category, filter, delivery, and harvest-date selectors.
class ChoiceChipRow<T> extends StatelessWidget {
  const ChoiceChipRow({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.gap = AppMetrics.chipGap,
  });

  final List<ChoiceChipOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: _ChoicePill(
              label: options[i].label,
              selected: options[i].value == selectedValue,
              onTap: () => onSelected(options[i].value),
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppMetrics.radiusChip);
    final fgColor = selected ? AppColors.surface : AppColors.ink;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? null : AppColors.surface,
          gradient: selected ? AppColors.tealGradient : null,
          borderRadius: radius,
          boxShadow: AppMetrics.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppMetrics.heightChip,
                  minWidth: AppMetrics.touchTargetMin,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Center(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppText.bodyBold.copyWith(color: fgColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
