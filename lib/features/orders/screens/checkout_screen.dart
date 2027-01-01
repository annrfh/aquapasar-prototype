import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/product_art.dart';
import '../../market/models/product.dart';
import '../controllers/checkout_controller.dart';
import '../models/order.dart';
import '../models/order_draft.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({required this.draft, super.key});

  final OrderDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = CheckoutController(draft);

    return StreamBuilder<Product?>(
      stream: ref.read(productRepositoryProvider).watch(draft.productId),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            product == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (product == null) {
          return AppPage(
            header: AppHeader(title: 'Checkout', onBack: () => context.pop()),
            body: const Center(child: Text('This product is unavailable.')),
          );
        }

        final store = ref.read(mockStoreProvider);
        final grower = [
          for (final account in store.accounts)
            if (account.id == product.growerId) account,
        ].firstOrNull;
        final methodLabel = draft.method == OrderMethod.delivery
            ? 'Delivery'
            : 'Pick up';
        final locationLabel = draft.method == OrderMethod.delivery
            ? draft.address
            : 'Collect from ${grower?.farm ?? 'the farm'}';

        return AppPage(
          header: AppHeader(
            title: 'Check my order',
            onBack: () => context.pop(),
            compact: true,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.tileMint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: ProductArt(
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
                          Text(product.name, style: AppText.cardTitle),
                          const SizedBox(height: 4),
                          Text(
                            formatUnitQuantity(draft.qty, product.unit.name),
                            style: AppText.body,
                          ),
                          Text(
                            '${formatMoney(draft.unitPrice)} / ${product.unit.name}',
                            style: AppText.bodyBold,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(methodLabel, style: AppText.cardTitle),
                    const SizedBox(height: 4),
                    Text(locationLabel, style: AppText.body),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Item sum',
                      value: formatMoney(controller.itemTotal),
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: 'Delivery',
                      value: formatMoney(controller.deliveryFee),
                    ),
                    const Divider(height: 24),
                    _SummaryRow(
                      label: 'Total',
                      value: formatMoney(controller.total),
                      emphasized: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      color: AppColors.tealEnd,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Cash on receipt', style: AppText.bodyBold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Change something',
                variant: AppButtonVariant.white,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized ? AppText.cardTitle : AppText.bodyBold;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: style.copyWith(
            color: emphasized ? AppColors.tealEnd : AppColors.ink,
          ),
        ),
      ],
    );
  }
}
