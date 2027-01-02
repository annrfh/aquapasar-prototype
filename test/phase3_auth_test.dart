import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/reduced_motion.dart';

void main() {
  setUpReducedMotionForWidgetTests();

  Future<void> pumpApp(WidgetTester tester, MockStore store) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const AquaPasarApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder textFieldWithHint(String hint) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.hintText == hint,
    );
  }

  testWidgets('grower sign-up validates details and password', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);

    await tester.tap(find.text('I am a grower'));
    await tester.pumpAndSettle();
    expect(find.text('Your details'), findsOneWidget);
    expect(find.text('Grower account'), findsOneWidget);

    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your name and phone number.'), findsOneWidget);

    await tester.enterText(
      textFieldWithHint('For example Ahmad'),
      'Ahmad Test',
    );
    await tester.enterText(textFieldWithHint('012 345 6789'), '0131111111');
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sample code: 4821'), findsOneWidget);

    await tester.enterText(textFieldWithHint('4821'), '1111');
    await tester.pump();
    expect(find.text('Enter the code 4821.'), findsOneWidget);

    await tester.enterText(textFieldWithHint('4821'), '4821');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a password'), findsOneWidget);
    expect(find.text('Show password'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);

    await tester.enterText(textFieldWithHint('At least 6 characters'), '123');
    await tester.pump();
    expect(find.text('Done'), findsNothing);

    await tester.enterText(
      textFieldWithHint('At least 6 characters'),
      'secret1',
    );
    await tester.pump();
    expect(
      tester
          .widget<TextField>(textFieldWithHint('At least 6 characters'))
          .obscureText,
      isTrue,
    );
    await tester.tap(find.text('Show password'));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(textFieldWithHint('At least 6 characters'))
          .obscureText,
      isFalse,
    );
    await tester.tap(find.text('Hide password'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(store.session?.role.name, 'grower');
    expect(find.text('Good morning, Ahmad Test'), findsOneWidget);
  });

  testWidgets('buyer sign-up completes and opens the buyer market', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);

    await tester.tap(find.text('I am a buyer'));
    await tester.pumpAndSettle();
    await tester.enterText(
      textFieldWithHint('For example Ahmad'),
      'Siti Buyer',
    );
    await tester.enterText(textFieldWithHint('012 345 6789'), '0198765432');
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    await tester.enterText(textFieldWithHint('4821'), '4821');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await tester.enterText(
      textFieldWithHint('At least 6 characters'),
      'secret1',
    );
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Fresh today, Siti Buyer'), findsOneWidget);
  });

  testWidgets('duplicate phone shows the login option', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);

    await tester.tap(find.text('I am a grower'));
    await tester.pumpAndSettle();
    await tester.enterText(
      textFieldWithHint('For example Ahmad'),
      'Duplicate User',
    );
    await tester.enterText(textFieldWithHint('012 345 6789'), '0123456789');
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    await tester.enterText(textFieldWithHint('4821'), '4821');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(
      textFieldWithHint('At least 6 characters'),
      'secret1',
    );
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(
      find.text('This phone number is already registered.'),
      findsOneWidget,
    );
    expect(find.text('Log in instead'), findsOneWidget);
  });

  testWidgets('short password displays the minimum-length message', (
    tester,
  ) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);
    await tester.tap(find.text('I am a grower'));
    await tester.pumpAndSettle();
    await tester.enterText(
      textFieldWithHint('For example Ahmad'),
      'Ahmad Test',
    );
    await tester.enterText(textFieldWithHint('012 345 6789'), '0131111111');
    await tester.tap(find.text('Send me a code'));
    await tester.pumpAndSettle();
    await tester.enterText(textFieldWithHint('4821'), '4821');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(textFieldWithHint('At least 6 characters'), '123');
    await tester.pump();

    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('registration screens remain usable at 320 dp width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);
    await tester.tap(find.text('I am a grower'));
    await tester.pumpAndSettle();

    expect(find.text('Send me a code'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration actions remain reachable with keyboard insets', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    await pumpApp(tester, store);
    await tester.tap(find.text('I am a grower'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();

    await tester.enterText(
      textFieldWithHint('For example Ahmad'),
      'Ahmad Test',
    );
    await tester.enterText(textFieldWithHint('012 345 6789'), '0131111111');

    Future<void> bringActionIntoView(Finder action) async {
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      final actionBottom = tester.getRect(action).bottom;
      final scrollViewportBottom = tester
          .getRect(find.byType(SingleChildScrollView).first)
          .bottom;
      expect(actionBottom, lessThanOrEqualTo(scrollViewportBottom));
    }

    final sendCode = find.text('Send me a code');
    await bringActionIntoView(sendCode);
    await tester.tap(sendCode);
    await tester.pumpAndSettle();

    await tester.enterText(textFieldWithHint('4821'), '4821');
    await tester.pump();
    final next = find.text('Next');
    await bringActionIntoView(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    await tester.enterText(
      textFieldWithHint('At least 6 characters'),
      'secret1',
    );
    await tester.pump();
    final done = find.text('Done');
    await bringActionIntoView(done);
    await tester.tap(done);
    await tester.pumpAndSettle();

    expect(store.session?.role.name, 'grower');
  });
}
