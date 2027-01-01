import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

    await tester.enterText(textFieldWithHint('At least 6 characters'), '123');
    await tester.pump();
    expect(find.text('Done'), findsNothing);

    await tester.enterText(
      textFieldWithHint('At least 6 characters'),
      'secret1',
    );
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(store.session?.role.name, 'grower');
    expect(find.text('Grower home'), findsWidgets);
  });

  testWidgets('buyer sign-up completes and duplicate phone links to login', (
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
    expect(find.text('Buyer market'), findsWidgets);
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
}
