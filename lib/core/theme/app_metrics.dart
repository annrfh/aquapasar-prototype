import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Design tokens for AquaPasar spacing, radii, heights, shadows, and scallop edge.
abstract final class AppMetrics {
  // Spacing
  static const double pagePaddingH = 20;
  static const double pagePaddingHCompact = 16;
  static const double sectionGap = 16;
  static const double itemGap = 10;
  static const double chipGap = 8;

  // Radii
  static const double radiusCard = 20;
  static const double radiusCardLarge = 24;
  static const double radiusInput = 16;
  static const double radiusButton = 26;
  static const double radiusChip = 24;
  static const double radiusNavTop = 28;
  static const double radiusSellButton = 30;
  static const double radiusIconTile = 20;

  // Minimum / standard heights
  static const double heightButton = 52;
  static const double heightChip = 48;
  static const double heightInput = 54;
  static const double heightStepper = 52;
  static const double heightNavItem = 56;
  static const double heightSellButton = 60;
  static const double touchTargetMin = 48;

  // Header scallop edge
  static const double scallopHeight = 18;
  static const double scallopPeriod = 39;

  // Shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: AppColors.cardShadowHard,
      offset: Offset(0, 4),
      blurRadius: 0,
    ),
    BoxShadow(
      color: AppColors.cardShadowSoft,
      offset: Offset(0, 10),
      blurRadius: 20,
    ),
  ];

  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: AppColors.navShadow,
      offset: Offset(0, -8),
      blurRadius: 24,
    ),
  ];

  static const List<BoxShadow> sellButtonShadow = [
    BoxShadow(color: AppColors.sellLip, offset: Offset(0, 6), blurRadius: 0),
  ];
}
