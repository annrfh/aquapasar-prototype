import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../core/theme/app_text.dart';

enum BuyerTab { market, orders }

/// Bottom navigation bar for buyer screens (Market and My orders).
class BuyerNavBar extends StatelessWidget {
  const BuyerNavBar({
    super.key,
    required this.currentTab,
    required this.onSelected,
  });

  final BuyerTab currentTab;
  final ValueChanged<BuyerTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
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
            child: _BuyerNavItem(
              label: 'Market',
              iconAsset: 'assets/art/nav_market.svg',
              selected: currentTab == BuyerTab.market,
              onTap: () => onSelected(BuyerTab.market),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _BuyerNavItem(
              label: 'My orders',
              iconAsset: 'assets/art/nav_orders.svg',
              selected: currentTab == BuyerTab.orders,
              onTap: () => onSelected(BuyerTab.orders),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyerNavItem extends StatelessWidget {
  const _BuyerNavItem({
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                          fontSize: 15,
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
