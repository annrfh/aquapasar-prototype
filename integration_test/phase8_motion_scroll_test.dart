import 'package:aqua_pasar__flutter_app/shared/widgets/product_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Animated product art scrolls in profile mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            itemCount: 36,
            itemBuilder: (context, index) {
              final artKey = switch (index % 4) {
                0 => 'tilapia',
                1 => 'kangkung',
                2 => 'lettuce',
                _ => 'patin',
              };
              return SizedBox(
                height: 128,
                child: Center(
                  child: ProductArt(
                    artKey: artKey,
                    isFish: artKey == 'tilapia' || artKey == 'patin',
                    width: 96,
                    height: 96,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await binding.watchPerformance(() async {
      for (var index = 0; index < 6; index++) {
        await tester.drag(find.byType(ListView), const Offset(0, -420));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.drag(find.byType(ListView), const Offset(0, 420));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }, reportKey: 'phase8_animated_product_art_scroll');
  });
}
