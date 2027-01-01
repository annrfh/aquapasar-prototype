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
import '../../../shared/widgets/choice_chip_row.dart';
import '../../../shared/widgets/product_art.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_draft.dart';
import '../models/product.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int? _quantity;
  OrderMethod _method = OrderMethod.delivery;
  int _draftSequence = 0;

  @override
  Widget build(BuildContext context) {
    final store = ref.read(mockStoreProvider);
    final buyer = store.session;

    return StreamBuilder<Product?>(
      stream: ref.read(productRepositoryProvider).watch(widget.productId),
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
            header: AppHeader(
              title: 'Product unavailable',
              onBack: () => context.go(AppRoutes.buyerMarket),
            ),
            body: const Center(
              child: Text('This product is no longer listed.'),
            ),
          );
        }

        final initialQuantity = product.unit == ProductUnit.kg ? 2 : 5;
        _quantity ??= initialQuantity > product.stock
            ? product.stock
            : initialQuantity;
        var quantity = _quantity!;
        if (quantity > product.stock) {
          quantity = product.stock;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _quantity = quantity);
          });
        }

        final grower = [
          for (final account in store.accounts)
            if (account.id == product.growerId) account,
        ].firstOrNull;
        final address = _method == OrderMethod.delivery
            ? (buyer?.address ?? 'Add delivery address')
            : 'Collect from ${grower?.farm ?? 'the farm'}';
        final total = product.price * quantity;

        return AppPage(
          header: AppHeader(
            title: product.name,
            subtitle: '${grower?.farm ?? 'Local farm'} • ${grower?.km ?? 0} km',
            onBack: () => context.go(AppRoutes.buyerMarket),
            compact: true,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 180,
                  child: Center(
                    child: ProductArt(
                      artKey: product.art,
                      isFish: product.type == ProductType.fish,
                      fit: BoxFit.contain,
                      semanticLabel: product.name,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatMoney(product.price)} / ${product.unit.name}',
                      style: AppText.cardTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Harvested ${formatHarvestedDate(product.harvestedOn)}',
                      style: AppText.body,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stock: ${formatUnitQuantity(product.stock, product.unit.name)}',
                      style: AppText.bodyBold,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              QuantityStepper(
                value: quantity,
                displayValue: formatUnitQuantity(quantity, product.unit.name),
                min: 1,
                max: product.stock,
                onChanged: (value) => setState(() => _quantity = value),
              ),
              const SizedBox(height: 12),
              ChoiceChipRow<OrderMethod>(
                options: const [
                  ChoiceChipOption(
                    value: OrderMethod.delivery,
                    label: 'Delivery',
                  ),
                  ChoiceChipOption(value: OrderMethod.pickup, label: 'Pick up'),
                ],
                selectedValue: _method,
                onSelected: (method) => setState(() => _method = method),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.payments_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cash on receipt',
                            style: AppText.bodyBold,
                          ),
                          const SizedBox(height: 2),
                          Text(address, style: AppText.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Total ${formatMoney(total)}',
                textAlign: TextAlign.center,
                style: AppText.cardTitle.copyWith(color: AppColors.tealEnd),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Check my order',
                onPressed: product.stock > 0
                    ? () {
                        final draft = OrderDraft(
                          buyerId: buyer?.id ?? 'siti',
                          productId: product.id,
                          qty: quantity,
                          unitPrice: product.price,
                          method: _method,
                          address: address,
                          idempotencyKey:
                              'buyer-order-${DateTime.now().microsecondsSinceEpoch}-${_draftSequence++}',
                        );
                        context.push(AppRoutes.buyerCheckout, extra: draft);
                      }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
