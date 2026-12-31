import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';
import 'app_button.dart';

/// Standard centered loading indicator view.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.tealStart),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.mutedInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Standard empty-state card/view with optional call-to-action button.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.tileMint,
                borderRadius: BorderRadius.circular(AppMetrics.radiusIconTile),
              ),
              child: Icon(icon, size: 32, color: AppColors.tealMid),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: AppText.h2),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.mutedInk),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Standard error view with optional retry action.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.title,
    this.message,
    this.retryLabel = 'Try again',
    this.onRetry,
  });

  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.errorChip,
                borderRadius: BorderRadius.circular(AppMetrics.radiusIconTile),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 32,
                color: AppColors.errorText,
              ),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: AppText.h2),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.mutedInk),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: retryLabel,
                onPressed: onRetry,
                variant: AppButtonVariant.coral,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
