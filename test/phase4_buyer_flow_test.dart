import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/orders/data/mock_order_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order_draft.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/checkout_screen.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/my_orders_screen.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<MockStore> _pumpCheckout(WidgetTester tester, OrderDraft draft) async {
  final store = MockStore(
    api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
  );
  store.setSession(
    store.accounts.firstWhere((account) => account.role.name == 'buyer'),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: MaterialApp(home: CheckoutScreen(draft: draft)),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
  return store;
}

Future<MockStore> _pumpMyOrders(WidgetTester tester) async {
  final store = MockStore(
    api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
  );
  store.setSession(
    store.accounts.firstWhere((account) => account.role.name == 'buyer'),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: const MaterialApp(home: MyOrdersScreen()),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
  return store;
}

Future<(MockStore, GoRouter)> _pumpCheckoutRouter(
  WidgetTester tester,
  OrderDraft draft,
) async {
  final store = MockStore(
    api: MockApi(
      readDelay: Duration.zero,
      writeDelay: const Duration(milliseconds: 650),
    ),
  );
  store.setSession(
    store.accounts.firstWhere((account) => account.role.name == 'buyer'),
  );
  final router = GoRouter(
    initialLocation: '/buyer/market',
    routes: [
      GoRoute(
        path: '/buyer/market',
        builder: (_, _) => const Scaffold(body: Text('Market')),
      ),
      GoRoute(
        path: AppRoutes.buyerCheckout,
        builder: (_, _) => CheckoutScreen(draft: draft),
      ),
      GoRoute(
        path: AppRoutes.buyerSent,
        builder: (_, _) => const Scaffold(body: Text('Order sent')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  router.go(AppRoutes.buyerCheckout);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  return (store, router);
}

OrderDraft _draft({int qty = 2, String? idempotencyKey = 'test-order-intent'}) {
  return OrderDraft(
    buyerId: 'siti',
    productId: 't',
    qty: qty,
    unitPrice: 14,
    method: OrderMethod.delivery,
    address: '12 Jalan Melati, Taman Seri',
    idempotencyKey: idempotencyKey,
  );
}

void main() {
  test('browse to order appears in the buyer order repository', () async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    final repository = MockOrderRepository(store);

    final order = await repository.place(_draft());

    expect(order.buyerId, 'siti');
    expect(order.productId, 't');
    expect(order.qty, 2);
    expect(store.orders.where((item) => item.id == order.id), hasLength(1));
  });

  testWidgets('failed write shows retry and keeps the checkout draft', (
    tester,
  ) async {
    final store = await _pumpCheckout(tester, _draft());
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, '✓ Send order'))
          .variant,
      AppButtonVariant.teal,
    );
    final initialCount = store.orders
        .where((order) => order.buyerId == 'siti')
        .length;
    store.api.failNext('orders.place');

    await tester.tap(find.text('✓ Send order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(
      store.orders.where((order) => order.buyerId == 'siti').length,
      initialCount,
    );
    expect(
      find.text('Could not send the order. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('2 kg'), findsOneWidget);
  });

  testWidgets('double tap does not submit twice', (tester) async {
    final (store, _) = await _pumpCheckoutRouter(
      tester,
      _draft(idempotencyKey: 'same-send-intent'),
    );
    final initialCount = store.orders
        .where((order) => order.buyerId == 'siti')
        .length;

    await tester.tap(find.text('✓ Send order'));
    await tester.tap(find.text('✓ Send order'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      store.orders.where((order) => order.buyerId == 'siti').length,
      initialCount + 1,
    );
  });

  testWidgets('stock changed below draft quantity blocks sending', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'buyer'),
    );
    final tilapia = store.findProduct('t')!;
    store.replaceProduct(tilapia.copyWith(stock: 1));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: MaterialApp(home: CheckoutScreen(draft: _draft(qty: 2))),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    await tester.tap(find.text('✓ Send order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(store.orders.where((order) => order.buyerId == 'siti').length, 1);
    expect(
      find.text('The available stock changed. Please change your quantity.'),
      findsOneWidget,
    );
  });

  testWidgets('new order appears newest in My orders', (tester) async {
    final store = await _pumpMyOrders(tester);
    final repository = MockOrderRepository(store);
    await repository.place(_draft());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('2 orders'), findsOneWidget);
    expect(find.text('Red tilapia'), findsWidgets);
  });
}
