import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/market/data/mock_product_repository.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product_draft.dart';
import 'package:aqua_pasar__flutter_app/features/stall/screens/stock_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/reduced_motion.dart';

Future<(MockStore, GoRouter)> _pumpStock(
  WidgetTester tester, {
  MockStore? existingStore,
  String productId = 't',
  int? initialStock,
}) async {
  final store =
      existingStore ??
      MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
  store.setSession(store.accounts.first);
  if (initialStock != null) {
    store.replaceProduct(
      store.findProduct(productId)!.copyWith(stock: initialStock),
    );
  }
  final router = GoRouter(
    initialLocation: '/stall',
    routes: [
      GoRoute(
        path: '/stall',
        builder: (_, _) => const Scaffold(body: Text('Stall')),
      ),
      GoRoute(
        path: '/stock/:productId',
        builder: (_, state) =>
            StockScreen(productId: state.pathParameters['productId']!),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  router.push('/stock/$productId');
  await tester.pumpAndSettle();
  return (store, router);
}

Future<void> _tapVisible(WidgetTester tester, String label) async {
  final finder = find.text(label).first;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpReducedMotionForWidgetTests();

  testWidgets('stock edits save quantity and harvest date only on Save', (
    tester,
  ) async {
    final (store, _) = await _pumpStock(tester);

    await _tapVisible(tester, '+ Add');
    await _tapVisible(tester, 'Yesterday');
    expect(store.findProduct('t')!.stock, 18);
    expect(find.text('18 kg'), findsOneWidget);
    expect(find.text('19 kg'), findsOneWidget);

    await _tapVisible(tester, 'Save');

    final updated = store.findProduct('t')!;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    expect(updated.stock, 19);
    expect(updated.harvestedOn.year, yesterday.year);
    expect(updated.harvestedOn.month, yesterday.month);
    expect(updated.harvestedOn.day, yesterday.day);
    expect(find.text('Stall'), findsOneWidget);
  });

  testWidgets('published products can be opened and edited from the Stall', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(store.accounts.first);
    final product = await MockProductRepository(store).publish(
      ProductDraft(
        name: 'New spinach',
        type: ProductType.vegetable,
        art: 'leaf',
        price: 3,
        unit: ProductUnit.kg,
        stock: 18,
        growerId: 'ahmad',
        harvestedOn: DateTime.now(),
      ),
    );
    await _pumpStock(tester, existingStore: store, productId: product.id);

    expect(find.text('New spinach'), findsOneWidget);
    await _tapVisible(tester, '+ Add');
    await _tapVisible(tester, 'Save');
    expect(store.findProduct(product.id)!.stock, 19);
  });

  testWidgets('sold out stays a draft until Save and can be restocked', (
    tester,
  ) async {
    final (store, router) = await _pumpStock(tester);

    await _tapVisible(tester, 'Mark as sold out');
    expect(
      find.text('Marked as sold out. Use + Add to restock.'),
      findsOneWidget,
    );
    expect(store.findProduct('t')!.stock, 18);

    await _tapVisible(tester, 'Save');
    expect(store.findProduct('t')!.stock, 0);

    router.push('/stock/t');
    await tester.pumpAndSettle();
    await _tapVisible(tester, '+ Add');
    await _tapVisible(tester, 'Save');
    expect(store.findProduct('t')!.stock, 1);
  });

  testWidgets('back with unsaved edits asks before discarding', (tester) async {
    final (store, _) = await _pumpStock(tester);

    await _tapVisible(tester, '+ Add');
    await _tapVisible(tester, 'Back');
    expect(find.text('Discard changes?'), findsOneWidget);
    expect(store.findProduct('t')!.stock, 18);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('19 kg'), findsWidgets);

    await _tapVisible(tester, 'Back');
    await tester.tap(find.text('Discard changes'));
    await tester.pumpAndSettle();
    expect(find.text('Stall'), findsOneWidget);
    expect(store.findProduct('t')!.stock, 18);
  });

  testWidgets('grower stock route opens the stock editor', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(store.accounts.first);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.push(AppRoutes.growerStock.replaceAll(':productId', 't'));
    await tester.pumpAndSettle();

    expect(find.text('Update stock'), findsOneWidget);
    expect(find.text('Red tilapia'), findsOneWidget);
  });

  testWidgets('Checkpoint B: stock save reaches the buyer Market', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(store.accounts.first);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.push(AppRoutes.growerStock.replaceAll(':productId', 't'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, 'Mark as sold out');
    await _tapVisible(tester, 'Save');

    expect(store.findProduct('t')!.stock, 0);

    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'buyer'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fresh today, Siti'), findsOneWidget);
    expect(find.text('Red tilapia'), findsOneWidget);
    expect(find.text('Sold out'), findsOneWidget);
  });
}
