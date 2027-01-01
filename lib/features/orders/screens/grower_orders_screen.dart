import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/mock/mock_store.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/grower_nav_bar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../market/models/product.dart';
import '../controllers/grower_orders_controller.dart';
import '../models/order.dart';

class GrowerOrdersScreen extends ConsumerStatefulWidget {
  const GrowerOrdersScreen({super.key});

  @override
  ConsumerState<GrowerOrdersScreen> createState() => _GrowerOrdersScreenState();
}

class _GrowerOrdersScreenState extends ConsumerState<GrowerOrdersScreen> {
  GrowerOrdersController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.read(mockStoreProvider);
    final grower = store.session;
    if (grower == null) {
      return const Center(child: Text('Not signed in'));
    }

    _controller ??= GrowerOrdersController(
      growerId: grower.id,
      orderRepository: ref.read(orderRepositoryProvider),
    );

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final controller = _controller!;
        final newCount = controller.newOrders.length;
        final acceptedCount = controller.acceptedOrders.length;

        return AppPage(
          header: AppHeader(
            title: 'Orders',
            subtitle: '$newCount new, $acceptedCount accepted',
            compact: true,
          ),
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.orders,
            onSelected: (tab) {
              switch (tab) {
                case GrowerTab.home:
                  context.go(AppRoutes.growerHome);
                case GrowerTab.sell:
                  context.go(AppRoutes.growerSell);
                case GrowerTab.orders:
                  break;
              }
            },
          ),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : newCount == 0 && acceptedCount == 0
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 48),
                      SizedBox(height: 8),
                      Text('No active orders', textAlign: TextAlign.center),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.newOrders.isNotEmpty) ...[
                      const Text('● New', style: AppText.cardTitle),
                      const SizedBox(height: 8),
                      for (final order in controller.newOrders) ...[
                        _GrowerOrderCard(order: order, store: store),
                        const SizedBox(height: 12),
                      ],
                    ],
                    if (controller.acceptedOrders.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text('✓ Accepted', style: AppText.cardTitle),
                      const SizedBox(height: 8),
                      for (final order in controller.acceptedOrders) ...[
                        _GrowerOrderCard(order: order, store: store),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _GrowerOrderCard extends StatelessWidget {
  const _GrowerOrderCard({required this.order, required this.store});

  final Order order;
  final MockStore store;

  @override
  Widget build(BuildContext context) {
    final product = store.findProduct(order.productId);
    final buyer = [
      for (final account in store.accounts)
        if (account.id == order.buyerId) account,
    ].firstOrNull;
    final isPending = order.status == OrderStatus.pending;

    return InkWell(
      onTap: () => context.go(
        AppRoutes.growerOrderDetail.replaceAll(':orderId', order.id),
      ),
      borderRadius: BorderRadius.circular(16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product?.name ?? 'Product',
                    style: AppText.cardTitle,
                  ),
                ),
                StatusChip(
                  label: isPending ? 'New' : 'Accepted',
                  tone: isPending
                      ? StatusChipTone.warning
                      : StatusChipTone.success,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${buyer?.name ?? 'Buyer'} • ${formatUnitQuantity(order.qty, product?.unit == ProductUnit.bunch ? 'bunch' : 'kg')}',
              style: AppText.body,
            ),
            const SizedBox(height: 6),
            Text(
              formatMoney(order.qty * order.unitPrice),
              style: AppText.cardTitle,
            ),
          ],
        ),
      ),
    );
  }
}
