import 'package:aqua_pasar__flutter_app/core/theme/app_colors.dart';
import 'package:aqua_pasar__flutter_app/core/theme/app_metrics.dart';
import 'package:aqua_pasar__flutter_app/core/theme/app_text.dart';
import 'package:aqua_pasar__flutter_app/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppTheme uses expected AquaPasar tokens', () {
    final theme = AppTheme.light;

    expect(theme.scaffoldBackgroundColor, AppColors.pageBg);
    expect(theme.colorScheme.onSurface, AppColors.ink);
    expect(theme.textTheme.displaySmall?.fontFamily, AppText.displayFamily);
    expect(theme.textTheme.titleMedium?.fontFamily, AppText.displayFamily);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppText.bodyFamily);
    expect(AppMetrics.scallopHeight, 18);
    expect(AppMetrics.scallopPeriod, 39);
  });
}
