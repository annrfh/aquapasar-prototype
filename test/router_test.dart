import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/user_account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.go(AppRoutes.buyerMarket);
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Ahmad'), findsOneWidget);

    router.go('/not-a-registered-route');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);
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
  });
}
