import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App launches with AquaPasar title', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AquaPasarApp()));

    expect(find.text('AquaPasar'), findsOneWidget);
  });
}
