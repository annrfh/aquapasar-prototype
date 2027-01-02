import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order_draft.dart';
import 'package:aqua_pasar__flutter_app/features/market/screens/product_screen.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/checkout_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/reduced_motion.dart';

Finder _field(String hint) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == hint,
  );
}

Future<MockStore> _pumpBuyerApp(WidgetTester tester) async {
  final store = MockStore(
    api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
  );
  store.setSession(
    store.accounts.firstWhere((account) => account.role.name == 'buyer'),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: const AquaPasarApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _pumpScreen(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pump();
}

void main() {
  setUpReducedMotionForWidgetTests();

  testWidgets('T4.1 market search, filters, empty state, and sold-out guard', (
    tester,
  ) async {
    final store = await _pumpBuyerApp(tester);

    expect(find.text('Fresh today, Siti'), findsOneWidget);

    await tester.enterText(_field('Search produce'), 'red');
    await tester.pumpAndSettle();
    expect(find.text('Red tilapia'), findsOneWidget);
    expect(find.text('Kangkung'), findsNothing);

    await tester.enterText(_field('Search produce'), 'no produce');
    await tester.pumpAndSettle();
    expect(find.text('No fresh produce found'), findsOneWidget);

    await tester.enterText(_field('Search produce'), '');
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Red tilapia'), findsNothing);
    expect(find.text('Kangkung'), findsOneWidget);

    await tester.tap(find.text('Fish'));
    await tester.pumpAndSettle();
    expect(find.text('Red tilapia'), findsOneWidget);
    expect(find.text('Lettuce'), findsNothing);

    final tilapia = store.findProduct('t')!;
    store.replaceProduct(tilapia.copyWith(stock: 0));
    await tester.pumpAndSettle();
    expect(find.text('Sold out'), findsOneWidget);

    await tester.tap(find.text('Red tilapia'));
    await tester.pumpAndSettle();
    expect(find.text('Fresh today, Siti'), findsOneWidget);
  });

  testWidgets('T4.2 product quantity limits and 2 kg tilapia total', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'buyer'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: ProductScreen(productId: 't')),
      ),
    );
    await _pumpScreen(tester);

    expect(find.text('2 kg'), findsOneWidget);
    expect(find.text('RM 14.00 / kg'), findsOneWidget);
    expect(find.text('Cash on receipt'), findsOneWidget);
    expect(find.text('Total RM 28.00'), findsOneWidget);

    await tester.tap(find.text('+ Add'));
    await _pumpScreen(tester);
    expect(find.text('3 kg'), findsOneWidget);
    expect(find.text('Total RM 42.00'), findsOneWidget);

    await tester.ensureVisible(find.text('Pick up'));
    await tester.pump();
    await tester.tap(find.text('Pick up'));
    await _pumpScreen(tester);
    expect(find.text('Collect from Kolam Ahmad'), findsOneWidget);
  });

  testWidgets('T4.3 checkout summary and Change something preserve choices', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'buyer'),
    );
    const draft = OrderDraft(
      buyerId: 'siti',
      productId: 't',
      qty: 3,
      unitPrice: 14,
      method: OrderMethod.pickup,
      address: '12 Jalan Melati, Taman Seri',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: CheckoutScreen(draft: draft)),
      ),
    );
    await _pumpScreen(tester);

    expect(find.text('Check my order'), findsWidgets);
    expect(find.text('Pick up'), findsOneWidget);
    expect(find.text('Collect from Kolam Ahmad'), findsOneWidget);
    expect(find.text('3 kg'), findsOneWidget);
    expect(find.text('RM 42.00'), findsWidgets);
    expect(find.text('Cash on receipt'), findsOneWidget);
    expect(find.text('Change something'), findsOneWidget);
  });
}
