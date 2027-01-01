import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_page.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      scrollable: true,
      body: Column(
        children: [
          const SizedBox(height: 16),
          SvgPicture.asset(
            'assets/art/logo.svg',
            width: 136,
            height: 78,
            semanticsLabel: 'AquaPasar',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Who are you?', style: AppText.h2),
          ),
          const SizedBox(height: 12),
          _RoleCard(
            iconAsset: 'assets/art/role_grower.svg',
            iconBackground: AppColors.tileMint,
            title: 'I am a grower',
            subtitle: 'I want to sell fish or vegetables.',
            onTap: () => context.push('/register/grower/details'),
            iconWidth: 44,
            iconHeight: 40,
          ),
          const SizedBox(height: 12),
          _RoleCard(
            iconAsset: 'assets/art/role_buyer.svg',
            iconBackground: AppColors.tileMint,
            title: 'I am a buyer',
            subtitle: 'I want fresh produce.',
            onTap: () => context.push('/register/buyer/details'),
            iconWidth: 52,
            iconHeight: 30,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppMetrics.heightButton),
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.tealEnd,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppMetrics.radiusButton),
                ),
              ),
              onPressed: () => context.push(AppRoutes.login),
              child: const Text(
                'I already have an account',
                style: TextStyle(
                  fontFamily: AppText.bodyFamily,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.iconAsset,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.iconWidth,
    required this.iconHeight,
  });

  final String iconAsset;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final double iconWidth;
  final double iconHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppMetrics.radiusCardLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppMetrics.radiusCardLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 110),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(
                      AppMetrics.radiusIconTile,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    iconAsset,
                    width: iconWidth,
                    height: iconHeight,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppText.cardTitle),
                      Text(subtitle, style: AppText.body),
                    ],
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
