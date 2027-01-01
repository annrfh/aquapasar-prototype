import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/order_progress.dart';
import '../../../shared/widgets/product_art.dart';
import '../models/order.dart';

class OrderSentScreen extends ConsumerWidget {
  const OrderSentScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Order?>(
      stream: ref.read(orderRepositoryProvider).watch(orderId),
      builder: (context, snapshot) {
        final order = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (order == null) {
          return AppPage(
            header: AppHeader(
              title: 'Order unavailable',
              onBack: () => context.go(AppRoutes.buyerMarket),
            ),
            body: const Center(child: Text('This order could not be found.')),
          );
        }

        final store = ref.read(mockStoreProvider);
        final product = store.findProduct(order.productId);
        final grower = [
          for (final account in store.accounts)
            if (product != null && account.id == product.growerId) account,
        ].firstOrNull;
        final total = order.qty * order.unitPrice;

        return AppPage(
          header: AppHeader(title: 'Order sent', compact: true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                gradient: AppColors.heroAquaGradient,
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 48,
                      color: AppColors.successMid,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${grower?.farm ?? 'The grower'} will confirm',
                      textAlign: TextAlign.center,
                      style: AppText.cardTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.tileMint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: product == null
                          ? const Icon(Icons.inventory_2_outlined)
                          : ProductArt(
                              artKey: product.art,
                              isFish: product.type.name == 'fish',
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
                            formatUnitQuantity(
                              order.qty,
                              product?.unit.name ?? 'kg',
                            ),
                            style: AppText.body,
                          ),
                          Text(
                            formatMoney(total),
                            style: AppText.cardTitle.copyWith(
                              color: AppColors.tealEnd,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: const OrderProgress(stage: OrderProgressStage.sent),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Back to Market',
                onPressed: () => context.go(AppRoutes.buyerMarket),
              ),
            ],
          ),
        );
      },
    );
  }
}
