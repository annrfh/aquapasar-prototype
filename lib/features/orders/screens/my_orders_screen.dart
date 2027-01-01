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
import '../../../shared/widgets/buyer_nav_bar.dart';
import '../../../shared/widgets/order_progress.dart';
import '../../../shared/widgets/product_art.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../market/models/product.dart';
import '../models/order.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.read(mockStoreProvider);
    final buyer = store.session;

    return StreamBuilder<List<Order>>(
      stream: ref.read(orderRepositoryProvider).watchForBuyer(buyer?.id ?? ''),
      builder: (context, snapshot) {
        final orders = [...?snapshot.data]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final countLabel =
            '${orders.length} '
            '${orders.length == 1 ? 'order' : 'orders'}';

        return AppPage(
          header: AppHeader(
            title: 'My orders',
            subtitle: countLabel,
            compact: true,
          ),
          bottomNavigationBar: BuyerNavBar(
            currentTab: BuyerTab.orders,
            onSelected: (tab) {
              if (tab == BuyerTab.market) {
                context.go(AppRoutes.buyerMarket);
              }
            },
          ),
          body:
              snapshot.connectionState == ConnectionState.waiting &&
                  snapshot.data == null
              ? const Center(child: CircularProgressIndicator())
              : orders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 48),
                      SizedBox(height: 8),
                      Text('No orders yet', textAlign: TextAlign.center),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final order in orders) ...[
                      _OrderCard(order: order, store: store),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.store});

  final Order order;
  final MockStore store;

  @override
  Widget build(BuildContext context) {
    final product = store.findProduct(order.productId);
    final total = order.qty * order.unitPrice;
    final status = switch (order.status) {
      OrderStatus.pending => (
        label: 'Pending',
        tone: StatusChipTone.warning,
        stage: OrderProgressStage.sent,
        rejected: false,
      ),
      OrderStatus.accepted => (
        label: 'Accepted',
        tone: StatusChipTone.success,
        stage: OrderProgressStage.accepted,
        rejected: false,
      ),
      OrderStatus.rejected => (
        label: 'Rejected',
        tone: StatusChipTone.error,
        stage: OrderProgressStage.sent,
        rejected: true,
      ),
      OrderStatus.delivered => (
        label: 'Delivered',
        tone: StatusChipTone.teal,
        stage: OrderProgressStage.delivered,
        rejected: false,
      ),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F3F1),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(6),
                child: product == null
                    ? const Icon(Icons.inventory_2_outlined)
                    : ProductArt(
                        artKey: product.art,
                        isFish: product.type == ProductType.fish,
                        fit: BoxFit.contain,
                        semanticLabel: product.name,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ?? 'Order item',
                      style: AppText.cardTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatUnitQuantity(order.qty, product?.unit.name ?? 'kg'),
                      style: AppText.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(label: status.label, tone: status.tone),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatMoney(total),
            textAlign: TextAlign.right,
            style: AppText.cardTitle.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 10),
          OrderProgress(stage: status.stage, rejected: status.rejected),
        ],
      ),
    );
  }
}
