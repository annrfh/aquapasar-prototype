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
import '../../../shared/widgets/status_chip.dart';
import '../controllers/order_decision_controller.dart';
import '../models/order.dart';

class GrowerOrderScreen extends ConsumerStatefulWidget {
  const GrowerOrderScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<GrowerOrderScreen> createState() => _GrowerOrderScreenState();
}

class _GrowerOrderScreenState extends ConsumerState<GrowerOrderScreen> {
  OrderDecisionController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _confirmReject(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep the order'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes, reject it'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _controller?.reject();
    }
  }

  @override
  Widget build(BuildContext context) {
    _controller ??= OrderDecisionController(
      orderId: widget.orderId,
      orderRepository: ref.read(orderRepositoryProvider),
      productRepository: ref.read(productRepositoryProvider),
    );

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final controller = _controller!;
        final order = controller.order;
        if (order == null) {
          return AppPage(
            header: AppHeader(
              title: 'Order',
              onBack: () => context.go(AppRoutes.growerOrders),
              compact: true,
            ),
            body: const Center(child: Text('Order not found')),
          );
        }

        final product = controller.product;
        final store = ref.read(mockStoreProvider);
        final buyer = [
          for (final account in store.accounts)
            if (account.id == order.buyerId) account,
        ].firstOrNull;
        final finished =
            order.status == OrderStatus.accepted ||
            order.status == OrderStatus.rejected ||
            order.status == OrderStatus.delivered;

        return AppPage(
          header: AppHeader(
            title: order.id,
            subtitle: buyer?.name ?? 'Buyer',
            onBack: () => context.go(AppRoutes.growerOrders),
            compact: true,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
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
                          label: switch (order.status) {
                            OrderStatus.pending => 'New',
                            OrderStatus.accepted => 'Accepted',
                            OrderStatus.rejected => 'Rejected',
                            OrderStatus.delivered => 'Delivered',
                          },
                          tone: switch (order.status) {
                            OrderStatus.pending => StatusChipTone.warning,
                            OrderStatus.accepted ||
                            OrderStatus.delivered => StatusChipTone.success,
                            OrderStatus.rejected => StatusChipTone.error,
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${formatUnitQuantity(order.qty, product?.unit.name ?? 'kg')} × ${formatMoney(order.unitPrice)}',
                      style: AppText.body,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total ${formatMoney(order.qty * order.unitPrice)}',
                      style: AppText.cardTitle.copyWith(fontSize: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.method == OrderMethod.delivery
                          ? 'Delivery'
                          : 'Pick up',
                      style: AppText.cardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(order.address, style: AppText.body),
                    const SizedBox(height: 6),
                    Text(
                      order.scheduledAt == null
                          ? 'Time to be arranged'
                          : formatScheduledDate(order.scheduledAt!),
                      style: AppText.body,
                    ),
                    const SizedBox(height: 6),
                    Text('Cash on receipt', style: AppText.bodyBold),
                  ],
                ),
              ),
              if (controller.errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  controller.errorText!,
                  style: AppText.body.copyWith(color: AppColors.errorText),
                ),
              ],
              if (!finished) ...[
                const SizedBox(height: 12),
                if (controller.hasEnoughStock)
                  Text(
                    '✓ Enough stock, you have ${product!.stock}',
                    style: AppText.bodyBold.copyWith(
                      color: AppColors.successInk,
                    ),
                  )
                else
                  Text(
                    'Not enough stock for this order',
                    style: AppText.bodyBold.copyWith(
                      color: AppColors.errorText,
                    ),
                  ),
                const SizedBox(height: 12),
                AppButton(
                  label: '✓ Accept order',
                  loading: controller.accepting,
                  onPressed: controller.hasEnoughStock
                      ? () => controller.accept()
                      : null,
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Reject',
                  variant: AppButtonVariant.dangerText,
                  loading: controller.rejecting,
                  onPressed: () => _confirmReject(context),
                ),
              ] else ...[
                const SizedBox(height: 12),
                Text(
                  order.status == OrderStatus.accepted
                      ? 'This order was accepted.'
                      : order.status == OrderStatus.rejected
                      ? 'This order was rejected.'
                      : 'This order was delivered.',
                  style: AppText.cardTitle,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
