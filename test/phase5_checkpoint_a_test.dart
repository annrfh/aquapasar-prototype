import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/market/data/mock_product_repository.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product_draft.dart';
import 'package:aqua_pasar__flutter_app/features/stall/controllers/sell_controller.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_button.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/reduced_motion.dart';

void main() {
  setUpReducedMotionForWidgetTests();

  test('T5.2 sell defaults, validation, and review draft', () {
    final controller = SellController(growerId: 'ahmad');

    expect(controller.category, SellCategory.fish);
    expect(controller.selectedName, 'Red tilapia');
    expect(controller.priceText, '14.00');
    expect(controller.quantity, 18);

    controller.setPriceText('0');
    expect(controller.validatePrice(), 'Price must be a number above 0');
    expect(controller.canContinue, isFalse);

    controller.setPriceText('3');
    controller.setQuantity(0);
    final draft = controller.buildDraft(harvestedOn: DateTime(2027, 1, 1));
    expect(controller.quantity, 1);
    expect(draft.growerId, 'ahmad');
    expect(draft.name, 'Red tilapia');
    expect(draft.price, 3);
    expect(draft.stock, 1);
  });

  test('T5.3 publish reaches grower and buyer streams', () async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    final repository = MockProductRepository(store);
    final draft = ProductDraft(
      name: 'Spinach',
      type: ProductType.vegetable,
      art: 'leaf',
      price: 3,
      unit: ProductUnit.kg,
      stock: 18,
      growerId: 'ahmad',
      harvestedOn: DateTime(2027, 1, 1),
    );

    final product = await repository.publish(draft);

    final growerProducts = await repository.watchByGrower('ahmad').first;
    final allProducts = await repository.watchAll().first;
    expect(growerProducts.any((item) => item.id == product.id), isTrue);
    expect(allProducts.any((item) => item.id == product.id), isTrue);
  });

  testWidgets('T5.1 published product appears on Grower Home', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'grower'),
    );
    await MockProductRepository(store).publish(
      ProductDraft(
        name: 'Checkpoint Spinach',
        type: ProductType.vegetable,
        art: 'leaf',
        price: 3,
        unit: ProductUnit.kg,
        stock: 18,
        growerId: 'ahmad',
        harvestedOn: DateTime(2027, 1, 1),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Ahmad'), findsOneWidget);
    expect(find.text('Checkpoint Spinach'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Check order'))
          .variant,
      AppButtonVariant.coral,
    );
  });

  testWidgets('T5.1 Grower Home products follow the two-column reference', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;

      final store = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
      store.setSession(
        store.accounts.firstWhere((account) => account.role.name == 'grower'),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [mockStoreProvider.overrideWithValue(store)],
          child: const AquaPasarApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('On your stall'), findsOneWidget);
      final featured = tester.getRect(
        find
            .ancestor(
              of: find.text('Red tilapia'),
              matching: find.byType(AppCard),
            )
            .first,
      );
      final second = tester.getRect(
        find
            .ancestor(of: find.text('Kangkung'), matching: find.byType(AppCard))
            .first,
      );
      final third = tester.getRect(
        find
            .ancestor(of: find.text('Lettuce'), matching: find.byType(AppCard))
            .first,
      );

      expect(featured.left, lessThan(second.left));
      expect(featured.top, closeTo(second.top, 1));
      expect(featured.bottom, closeTo(third.bottom, 1));
      expect(second.left, closeTo(third.left, 1));
      expect(second.top, lessThan(third.top));
      expect(featured.height, closeTo(192, 1));
      expect(second.width / featured.width, closeTo(1.15, 0.02));
      expect(second.left - featured.right, closeTo(10, 1));
      expect(third.top - second.bottom, closeTo(8, 1));

      expect(tester.widget<Text>(find.text('Red tilapia')).style?.fontSize, 19);
      expect(tester.widget<Text>(find.text('18 kg')).style?.fontSize, 30);
      final featuredPrice = tester.getRect(find.text('RM 14.00 / kg'));
      expect(
        tester.widget<Text>(find.text('RM 14.00 / kg')).style?.fontSize,
        15,
      );
      expect(
        tester.widget<Text>(find.text('RM 14.00 / kg')).style?.height,
        1.2,
      );
      expect(featured.bottom - featuredPrice.bottom, closeTo(14, 1));
      for (final text in [
        'Kangkung',
        '30 bunches',
        'RM 2.50 / bunch',
        'Lettuce',
        '12 kg',
        'RM 9.00 / kg',
      ]) {
        final textWidget = tester.widget<Text>(find.text(text));
        expect(
          textWidget.style?.fontSize,
          text == 'Kangkung' || text == 'Lettuce' ? 17 : 15,
          reason: '$text should match the reference size',
        );
        expect(textWidget.style?.height, 1.15, reason: '$text line height');
      }
      expect(tester.takeException(), isNull, reason: 'Phone width: $width dp');
    }
  });

  testWidgets('T5.1 product preview fits at enlarged text scale', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    tester.view.physicalSize = const Size(360, 844);
    tester.view.devicePixelRatio = 1;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;

    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'grower'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Red tilapia'), findsOneWidget);
    expect(find.text('Kangkung'), findsOneWidget);
    expect(find.text('Lettuce'), findsOneWidget);
    final featured = tester.getRect(
      find
          .ancestor(
            of: find.text('Red tilapia'),
            matching: find.byType(AppCard),
          )
          .first,
    );
    expect(featured.height, greaterThan(192));
    expect(tester.takeException(), isNull);
  });

  testWidgets('T5.3 published product appears on Buyer Market', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'grower'),
    );
    final repository = MockProductRepository(store);
    await repository.publish(
      ProductDraft(
        name: 'Checkpoint Spinach',
        type: ProductType.vegetable,
        art: 'leaf',
        price: 3,
        unit: ProductUnit.kg,
        stock: 18,
        growerId: 'ahmad',
        harvestedOn: DateTime(2027, 1, 1),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Ahmad'), findsOneWidget);

    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'buyer'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fresh today, Siti'), findsOneWidget);
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search produce',
      ),
      'Checkpoint',
    );
    await tester.pumpAndSettle();
    expect(find.text('Checkpoint Spinach'), findsOneWidget);
  });

  testWidgets('T5.3/T5.4 published product appears on Grower Stall', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role.name == 'grower'),
    );
    await MockProductRepository(store).publish(
      ProductDraft(
        name: 'Stall Spinach',
        type: ProductType.vegetable,
        art: 'leaf',
        price: 3,
        unit: ProductUnit.kg,
        stock: 18,
        growerId: 'ahmad',
        harvestedOn: DateTime(2027, 1, 1),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.go(AppRoutes.growerStall);
    await tester.pumpAndSettle();

    expect(find.text('Stall Spinach'), findsOneWidget);
  });
}
