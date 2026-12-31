import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

enum OrderProgressStage { sent, accepted, delivered }

/// Three-step horizontal order progress indicator: Sent, Accepted, Delivered.
class OrderProgress extends StatelessWidget {
  const OrderProgress({super.key, required this.stage, this.rejected = false});

  final OrderProgressStage stage;
  final bool rejected;

  int get _activeCount {
    if (rejected) {
      return 0;
    }
    return switch (stage) {
      OrderProgressStage.sent => 1,
      OrderProgressStage.accepted => 2,
      OrderProgressStage.delivered => 3,
    };
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Sent', 'Accepted', 'Delivered'];
    final activeCount = _activeCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: i < activeCount
                        ? AppColors.successMid
                        : AppColors.borderSoft,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    fontSize: 13,
                    color: i < activeCount ? AppColors.ink : AppColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
