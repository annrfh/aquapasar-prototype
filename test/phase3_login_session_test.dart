import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/core/mock/session_persistence.dart';
import 'package:aqua_pasar__flutter_app/features/auth/data/mock_auth_repository.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'helpers/reduced_motion.dart';

Finder _field(String hint) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == hint,
  );
}

Future<MockStore> _pumpApp(WidgetTester tester, {bool signedIn = false}) async {
  final store = MockStore(
    api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
  );
  if (signedIn) store.setSession(store.accounts.first);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [mockStoreProvider.overrideWithValue(store)],
      child: const AquaPasarApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _openLogin(WidgetTester tester) async {
  await tester.tap(find.text('I already have an account'));
  await tester.pumpAndSettle();
}

void main() {
  setUpReducedMotionForWidgetTests();

  testWidgets('grower login signs in and opens grower home', (tester) async {
    final store = await _pumpApp(tester);
    await _openLogin(tester);

    await tester.enterText(_field('012 345 6789'), '012 345 6789');
    await tester.enterText(_field('Your password'), 'demo123');
    await tester.tap(find.text('Log in as grower'));
    await tester.pumpAndSettle();

    expect(store.session?.id, 'ahmad');
    expect(find.text('Good morning, Ahmad'), findsOneWidget);
  });

  testWidgets('buyer login signs in and opens buyer market', (tester) async {
    final store = await _pumpApp(tester);
    await _openLogin(tester);

    await tester.enterText(_field('012 345 6789'), '0134567890');
    await tester.enterText(_field('Your password'), 'demo123');
    await tester.tap(find.text('Log in as buyer'));
    await tester.pumpAndSettle();

    expect(store.session?.id, 'siti');
    expect(find.text('Fresh today, Siti'), findsOneWidget);
  });

  testWidgets('wrong password shows inline error and retains entered values', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openLogin(tester);

    await tester.enterText(_field('012 345 6789'), '012 345 6789');
    await tester.enterText(_field('Your password'), 'wrong-pass');
    await tester.tap(find.text('Log in as grower'));
    await tester.pumpAndSettle();

    expect(find.text('Phone number or password is incorrect.'), findsOneWidget);
    expect(
      tester.widget<TextField>(_field('012 345 6789')).controller?.text,
      '012 345 6789',
    );
    expect(
      tester.widget<TextField>(_field('Your password')).controller?.text,
      'wrong-pass',
    );
  });

  testWidgets('login write failure shows feedback and retains inputs', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    await _openLogin(tester);
    await tester.enterText(_field('012 345 6789'), '012 345 6789');
    await tester.enterText(_field('Your password'), 'demo123');
    store.api.failNext('auth.signIn');

    await tester.tap(find.text('Log in as grower'));
    await tester.pumpAndSettle();

    expect(find.text('Could not log in. Please try again.'), findsOneWidget);
    expect(
      tester.widget<TextField>(_field('012 345 6789')).controller?.text,
      '012 345 6789',
    );
    expect(
      tester.widget<TextField>(_field('Your password')).controller?.text,
      'demo123',
    );
    expect(store.session, isNull);
  });

  testWidgets('startup restores an existing session to its role home', (
    tester,
  ) async {
    await _pumpApp(tester, signedIn: true);
    expect(find.text('Good morning, Ahmad'), findsOneWidget);
    expect(find.text('Who are you?'), findsNothing);
  });

  test(
    'restores and clears seeded demo session across store recreation',
    () async {
      final persistence = MemorySessionPersistence();
      final firstStore = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
        sessionPersistence: persistence,
      );
      await MockAuthRepository(firstStore)
          .signIn('0123456789', 'demo123', Role.grower);

      final recreatedStore = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
        sessionPersistence: persistence,
      );
      expect(await recreatedStore.watchSession().first, firstStore.session);
      expect(await persistence.readAccountId(), 'ahmad');

      await MockAuthRepository(recreatedStore).signOut();
      final afterSignOut = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
        sessionPersistence: persistence,
      );
      expect(await afterSignOut.watchSession().first, isNull);
      expect(await persistence.readAccountId(), isNull);
    },
  );

  test(
    'preferences persistence stores only the demo account identity',
    () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final persistence = PreferencesSessionPersistence();

      await persistence.writeAccountId('ahmad');
      expect(await persistence.readAccountId(), 'ahmad');

      await persistence.writeAccountId(null);
      expect(await persistence.readAccountId(), isNull);
    },
  );

  testWidgets('sign out confirms, clears session, and Back stays signed out', (
    tester,
  ) async {
    final store = await _pumpApp(tester, signedIn: true);
    final context = tester.element(find.byType(AquaPasarApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);
    router.go(AppRoutes.growerSell);
    await tester.pumpAndSettle();
    expect(find.text('Sell'), findsWidgets);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Keep me signed in'));
    await tester.pumpAndSettle();
    expect(store.session?.id, 'ahmad');

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();

    expect(store.session, isNull);
    expect(find.text('Who are you?'), findsOneWidget);
    expect(find.text('Grower home'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(store.session, isNull);
    expect(find.text('Grower home'), findsNothing);

    router.go(AppRoutes.growerSell);
    await tester.pumpAndSettle();
    expect(find.text('Who are you?'), findsOneWidget);
    expect(find.text('Sell'), findsNothing);
    expect(store.session, isNull);
  });
}
