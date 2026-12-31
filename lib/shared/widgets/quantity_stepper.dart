import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';
import 'app_card.dart';

/// Quantity stepper card enforcing [min] and optional [max] bounds.
///
/// The caller supplies the formatted [displayValue] (e.g. `"18 kg"` or
/// `"5 bunches"`) so formatting stays in `core/format/`.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.displayValue,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.decrementText = '−',
    this.incrementText = '+ Add',
  });

  final int value;
  final String displayValue;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;
  final String decrementText;
  final String incrementText;

  bool get _canDecrement => value > min;
  bool get _canIncrement => max == null || value < max!;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          _StepperButton(
            label: decrementText,
            semanticLabel: 'Decrease quantity',
            enabled: _canDecrement,
            onPressed: _canDecrement ? () => onChanged(value - 1) : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                displayValue,
                textAlign: TextAlign.center,
                style: AppText.displayValue.copyWith(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _StepperButton(
            label: incrementText,
            semanticLabel: 'Increase quantity',
            enabled: _canIncrement,
            onPressed: _canIncrement ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.label,
    required this.semanticLabel,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppMetrics.radiusButton);

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Material(
          color: AppColors.softTeal,
          borderRadius: radius,
          child: InkWell(
            onTap: onPressed,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 64,
                minHeight: AppMetrics.heightStepper,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(child: Text(label, style: AppText.button)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
