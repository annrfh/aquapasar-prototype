import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/core/theme/app_colors.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/user_account.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/grower_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/reduced_motion.dart';

void main() {
  setUpReducedMotionForWidgetTests();

  test('router exposes public, grower, buyer, and unknown routes', () {
    final container = ProviderContainer(
      overrides: [
        mockStoreProvider.overrideWithValue(
          MockStore(
            api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = container.read(appRouterProvider);
    expect(router.configuration.routes, isNotEmpty);
  });

  test('signed-out grower route redirects to welcome', () {
    expect(roleGuardLocation(null, AppRoutes.growerHome), AppRoutes.welcome);
  });

  test('buyer route guard rejects a signed-in grower', () {
    const grower = UserAccount(
      id: 'ahmad',
      role: Role.grower,
      name: 'Ahmad',
      phone: '0123456789',
      password: 'demo123',
    );
    expect(
      roleGuardLocation(grower, AppRoutes.buyerMarket),
      AppRoutes.growerHome,
    );
  });

  testWidgets('grower routes use the grower shell and unknown fallback', (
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

    expect(find.text('Grower'), findsOneWidget);
    expect(find.text('Good morning, Ahmad'), findsOneWidget);
    _expectRoleAppBarGradient(tester);

    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.go(AppRoutes.buyerMarket);
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Ahmad'), findsOneWidget);

    router.go('/not-a-registered-route');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('grower shell keeps page navigation behind the keyboard', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;

    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role == Role.grower),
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
    router.go(AppRoutes.growerSell);
    await tester.pumpAndSettle();

    final priceField = find.byType(TextField);
    expect(priceField, findsOneWidget);
    await tester.tap(priceField);
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final navigation = find.byType(GrowerNavBar);
    final navigationRect = tester.getRect(navigation);
    expect(navigationRect.bottom, closeTo(800, 1));
    expect(
      navigationRect.top,
      greaterThan(500),
      reason: 'The Grower shell must not resize the nested Sell page.',
    );
    final scaffoldAncestors = find.ancestor(
      of: navigation,
      matching: find.byType(Scaffold),
    );
    expect(scaffoldAncestors, findsNWidgets(2));
    expect(
      tester.widget<Scaffold>(scaffoldAncestors.first).resizeToAvoidBottomInset,
      isFalse,
    );
    expect(
      tester.widget<Scaffold>(scaffoldAncestors.at(1)).resizeToAvoidBottomInset,
      isFalse,
    );
  });

  testWidgets('draft-dependent routes reject direct navigation', (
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

    router.go(AppRoutes.growerSellReview);
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);

    final buyer = store.accounts.firstWhere(
      (account) => account.role == Role.buyer,
    );
    store.setSession(buyer);
    await tester.pumpAndSettle();

    router.go(AppRoutes.buyerCheckout);
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('buyer routes use the buyer shell', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.role == Role.buyer),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buyer'), findsOneWidget);
    expect(find.text('Fresh today, Siti'), findsOneWidget);
    _expectRoleAppBarGradient(tester);
  });
}

void _expectRoleAppBarGradient(WidgetTester tester) {
  final appBar = tester.widget<AppBar>(find.byType(AppBar));
  expect(
    appBar.flexibleSpace,
    isA<DecoratedBox>().having(
      (background) => background.decoration,
      'decoration',
      isA<BoxDecoration>().having(
        (decoration) => decoration.gradient,
        'gradient',
        AppColors.tealHeaderGradient,
      ),
    ),
  );
}
