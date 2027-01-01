import 'package:aqua_pasar__flutter_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App launches at the welcome route', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AquaPasarApp()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Who are you?'), findsOneWidget);
    expect(find.text('I am a grower'), findsOneWidget);
    expect(find.text('I am a buyer'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });
}
