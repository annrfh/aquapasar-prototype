import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/orders/controllers/grower_orders_controller.dart';
import 'package:aqua_pasar__flutter_app/features/orders/data/mock_order_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/controllers/order_decision_controller.dart';
import 'package:aqua_pasar__flutter_app/features/market/data/mock_product_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order_draft.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/grower_orders_screen.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/grower_order_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'grower controller separates active orders and excludes rejected',
    () async {
      final store = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
      final repository = MockOrderRepository(store);
      final controller = GrowerOrdersController(
        growerId: 'ahmad',
        orderRepository: repository,
      );

      await repository.reject('AQP-0041');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(controller.newOrders, isEmpty);
      expect(controller.acceptedOrders, hasLength(1));

      controller.dispose();
    },
  );

  testWidgets('grower orders screen shows live sections', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.id == 'ahmad'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: GrowerOrdersScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('● New'), findsOneWidget);
    expect(find.text('✓ Accepted'), findsOneWidget);
    expect(find.textContaining('new,'), findsWidgets);
  });

  test('order decision controller accepts and rejects atomically', () async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    final orders = MockOrderRepository(store);
    final products = MockProductRepository(store);

    await orders.place(
      const OrderDraft(
        idempotencyKey: 'phase6-accept',
        buyerId: 'siti',
        productId: 't',
        qty: 2,
        unitPrice: 14,
        method: OrderMethod.delivery,
        address: '12 Jalan Melati, Taman Seri',
      ),
    );
    final placed = store.orders.last;

    final controller = OrderDecisionController(
      orderId: placed.id,
      orderRepository: orders,
      productRepository: products,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(controller.hasEnoughStock, isTrue);
    expect(await controller.accept(), isTrue);
    expect(store.findProduct('t')?.stock, 16);
    expect(store.orders.last.status, OrderStatus.accepted);

    final rejectResult = await orders.place(
      const OrderDraft(
        idempotencyKey: 'phase6-reject',
        buyerId: 'siti',
        productId: 't',
        qty: 1,
        unitPrice: 14,
        method: OrderMethod.pickup,
        address: 'Kolam Ahmad',
      ),
    );
    final rejectController = OrderDecisionController(
      orderId: rejectResult.id,
      orderRepository: orders,
      productRepository: products,
    );
    await Future<void>.delayed(Duration.zero);

    expect(await rejectController.reject(), isTrue);
    expect(store.findProduct('t')?.stock, 16);
    expect(store.orders.last.status, OrderStatus.rejected);

    controller.dispose();
    rejectController.dispose();
  });

  testWidgets('grower order detail shows unscheduled time fallback', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.id == 'ahmad'),
    );
    final orders = MockOrderRepository(store);
    final placed = await orders.place(
      const OrderDraft(
        idempotencyKey: 'phase6-unscheduled',
        buyerId: 'siti',
        productId: 't',
        qty: 2,
        unitPrice: 14,
        method: OrderMethod.delivery,
        address: '12 Jalan Melati, Taman Seri',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: MaterialApp(home: GrowerOrderScreen(orderId: placed.id)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Time to be arranged'), findsOneWidget);
  });
}
