import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';

enum GrowerTab { home, sell, orders }

/// Bottom navigation bar for grower screens with a raised centre Sell pill.
class GrowerNavBar extends StatelessWidget {
  const GrowerNavBar({
    super.key,
    required this.currentTab,
    required this.onSelected,
  });

  final GrowerTab currentTab;
  final ValueChanged<GrowerTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = 80.0 + bottomInset;
    final sellOverlap = 24.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = (constraints.maxWidth - 16).clamp(0.0, 1000.0);
        // Reserve proportional center space matching 10 : 13 : 10 flex ratio.
        final centerMaxWidth = contentWidth * (13 / 33) - 8;

        return SizedBox(
          height: barHeight + sellOverlap,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: barHeight,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppMetrics.radiusNavTop),
                  ),
                  boxShadow: AppMetrics.navShadow,
                ),
                padding: EdgeInsets.fromLTRB(8, 8, 8, 12 + bottomInset),
                child: Row(
                  children: [
                    Expanded(
                      flex: 10,
                      child: _GrowerNavItem(
                        label: 'Home',
                        iconAsset: 'assets/art/nav_home.svg',
                        selected: currentTab == GrowerTab.home,
                        onTap: () => onSelected(GrowerTab.home),
                      ),
                    ),
                    const Spacer(flex: 13),
                    Expanded(
                      flex: 10,
                      child: _GrowerNavItem(
                        label: 'Orders',
                        iconAsset: 'assets/art/nav_orders.svg',
                        selected: currentTab == GrowerTab.orders,
                        onTap: () => onSelected(GrowerTab.orders),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: _SellCenterButton(
                  selected: currentTab == GrowerTab.sell,
                  maxWidth: centerMaxWidth.clamp(88.0, 180.0),
                  onTap: () => onSelected(GrowerTab.sell),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GrowerNavItem extends StatelessWidget {
  const _GrowerNavItem({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppMetrics.radiusNavTop);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.softTeal : AppColors.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppMetrics.heightNavItem,
              minWidth: AppMetrics.touchTargetMin,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    iconAsset,
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(
                      AppColors.ink,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: AppText.bodyBold.copyWith(
                          color: AppColors.ink,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SellCenterButton extends StatelessWidget {
  const _SellCenterButton({
    required this.selected,
    required this.maxWidth,
    required this.onTap,
  });

  final bool selected;
  final double maxWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppMetrics.radiusSellButton);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Sell',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 96,
          maxWidth: maxWidth,
          minHeight: AppMetrics.heightSellButton,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.tealGradient,
            borderRadius: radius,
            boxShadow: AppMetrics.sellButtonShadow,
            border: selected
                ? Border.all(color: AppColors.focusRing, width: 4)
                : null,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'assets/art/nav_sell.svg',
                          width: 22,
                          height: 22,
                          colorFilter: const ColorFilter.mode(
                            AppColors.surface,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Sell',
                          maxLines: 1,
                          style: AppText.button.copyWith(
                            color: AppColors.surface,
                            fontSize: 16,
                          ),
                        ),
                      ],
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
