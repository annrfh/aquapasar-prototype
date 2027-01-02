import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/mock/mock_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/grower_nav_bar.dart';
import '../../../shared/widgets/product_art.dart';
import '../../auth/widgets/sign_out_dialog.dart';
import '../../market/models/product.dart';
import '../../orders/models/order.dart';
import '../controllers/grower_home_controller.dart';

class GrowerHomeScreen extends ConsumerStatefulWidget {
  const GrowerHomeScreen({super.key});

  @override
  ConsumerState<GrowerHomeScreen> createState() => _GrowerHomeScreenState();
}

class _GrowerHomeScreenState extends ConsumerState<GrowerHomeScreen> {
  GrowerHomeController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const SignOutDialog(),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.read(mockStoreProvider);
    final grower = store.session;
    final growerId = grower?.id ?? 'ahmad';
    _controller ??= GrowerHomeController(
      growerId: growerId,
      store: store,
      productRepository: ref.read(productRepositoryProvider),
      orderRepository: ref.read(orderRepositoryProvider),
    );

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final controller = _controller!;
        final products = controller.products;
        final pending = controller.oldestPendingOrder;
        final pickup = controller.nextAcceptedPickup;

        return AppPage(
          header: AppHeader(
            title: 'Good morning, ${grower?.name ?? 'Ahmad'}',
            subtitle: grower?.farm ?? 'Your farm',
            compact: true,
            trailing: Semantics(
              button: true,
              label: 'Sign out',
              child: InkWell(
                onTap: _signOut,
                borderRadius: BorderRadius.circular(24),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.surface,
                  child: Text(
                    (grower?.name.isNotEmpty == true
                        ? grower!.name.substring(0, 1).toUpperCase()
                        : 'A'),
                    style: AppText.h2.copyWith(color: AppColors.tealEnd),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.home,
            onSelected: (tab) {
              if (tab == GrowerTab.sell) {
                context.go(AppRoutes.growerSell);
              } else if (tab == GrowerTab.orders) {
                context.go(AppRoutes.growerOrders);
              }
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pending order', style: AppText.cardTitle),
              const SizedBox(height: 8),
              if (pending == null)
                _EmptyCard(
                  icon: Icons.check_circle_outline,
                  title: 'No pending orders',
                  subtitle: 'New orders will appear here.',
                )
              else
                _PendingOrderCard(order: pending, store: store),
              const SizedBox(height: 18),
              Text('On your stall', style: AppText.cardTitle),
              const SizedBox(height: 8),
              if (products.isEmpty)
                const _EmptyCard(
                  icon: Icons.eco_outlined,
                  title: 'Start your stall',
                  subtitle: 'Publish your first product.',
                )
              else
                _ProductPreview(products: products),
              if (products.isNotEmpty) ...[
                const SizedBox(height: 8),
                AppButton(
                  label: 'See all ${products.length}',
                  variant: AppButtonVariant.white,
                  onPressed: () => context.go(AppRoutes.growerStall),
                ),
              ],
              const SizedBox(height: 18),
              Text('Next accepted pick-up', style: AppText.cardTitle),
              const SizedBox(height: 8),
              if (pickup == null)
                const _EmptyCard(
                  icon: Icons.storefront_outlined,
                  title: 'No accepted pick-ups',
                  subtitle: 'Accepted pick-ups will appear here.',
                )
              else
                _PickupCard(order: pickup),
            ],
          ),
        );
      },
    );
  }
}

class _PendingOrderCard extends StatelessWidget {
  const _PendingOrderCard({required this.order, required this.store});

  final Order order;
  final MockStore store;

  @override
  Widget build(BuildContext context) {
    final product = store.findProduct(order.productId);
    final buyer = [
      for (final account in store.accounts)
        if (account.id == order.buyerId) account,
    ].firstOrNull;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.id, style: AppText.bodyBold),
          const SizedBox(height: 4),
          Text(
            '${buyer?.name ?? 'Buyer'} • ${product?.name ?? 'Product'}',
            style: AppText.body,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Check order',
            variant: AppButtonVariant.coral,
            pulsing: true,
            onPressed: () => context.go(
              AppRoutes.growerOrderDetail.replaceAll(':orderId', order.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  const _PickupCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final schedule = order.scheduledAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.id, style: AppText.bodyBold),
          const SizedBox(height: 4),
          Text(
            schedule == null
                ? 'Pick-up scheduled'
                : formatScheduledDate(schedule),
            style: AppText.body,
          ),
        ],
      ),
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final shown = products.take(3).toList();
    final large = shown.first;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final previewHeight = 192.0 * (textScale > 1 ? textScale : 1.0);
    final featuredTile = AppCard(
      color: AppColors.softTeal,
      padding: const EdgeInsets.all(14),
      onTap: () => context.push(
        AppRoutes.growerStock.replaceAll(':productId', large.id),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 78,
            child: ProductArt(
              artKey: large.art,
              isFish: large.type == ProductType.fish,
              semanticLabel: large.name,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            large.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.h2,
          ),
          Text(
            formatUnitQuantity(large.stock, large.unit.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.displayValue.copyWith(fontSize: 30, height: 1.1),
          ),
          Text(
            '${formatMoney(large.price)} / ${large.unit.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(color: AppColors.tealEnd, height: 1.2),
          ),
        ],
      ),
    );

    if (shown.length == 1) {
      return SizedBox(height: previewHeight, child: featuredTile);
    }

    return SizedBox(
      height: previewHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 20, child: featuredTile),
          const SizedBox(width: 10),
          Expanded(
            flex: 23,
            child: Column(
              mainAxisAlignment: shown.length == 2
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                for (var i = 1; i < shown.length; i++) ...[
                  if (i > 1) const SizedBox(height: 8),
                  if (shown.length == 2)
                    _SmallProductTile(product: shown[i])
                  else
                    Expanded(child: _SmallProductTile(product: shown[i])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallProductTile extends StatelessWidget {
  const _SmallProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      onTap: () => context.push(
        AppRoutes.growerStock.replaceAll(':productId', product.id),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final artWidth = constraints.maxWidth >= 140 ? 48.0 : 40.0;
          final artHeight = artWidth * 44 / 48;
          return Row(
            children: [
              SizedBox(
                width: artWidth,
                height: artHeight,
                child: ProductArt(
                  artKey: product.art,
                  isFish: product.type == ProductType.fish,
                  width: artWidth,
                  height: artHeight,
                  semanticLabel: product.name,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyBold.copyWith(
                        fontSize: 17,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      formatUnitQuantity(product.stock, product.unit.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontSize: 15, height: 1.15),
                    ),
                    Text(
                      '${formatMoney(product.price)} / ${product.unit.name}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        color: AppColors.tealEnd,
                        fontSize: 15,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.tealEnd),
          const SizedBox(height: 8),
          Text(title, style: AppText.cardTitle),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.mutedInk),
          ),
        ],
      ),
    );
  }
}
