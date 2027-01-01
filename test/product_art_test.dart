import 'package:aqua_pasar__flutter_app/core/theme/app_motion.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/product_art.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('ProductArt maps known keys and applies type fallbacks', () {
    expect(ProductArt.assetPathFor('tilapia'), ProductArt.tilapiaAsset);
    expect(ProductArt.assetPathFor('kangkung'), ProductArt.kangkungAsset);
    expect(ProductArt.assetPathFor('lettuce'), ProductArt.lettuceAsset);
    expect(ProductArt.assetPathFor('catfish'), ProductArt.catfishAsset);
    expect(
      ProductArt.assetPathFor('unknown_fish', isFish: true),
      ProductArt.fishGeneralAsset,
    );
    expect(
      ProductArt.assetPathFor('unknown_veg', isFish: false),
      ProductArt.leafAsset,
    );
  });

  testWidgets('All bundled art assets load and render cleanly', (
    WidgetTester tester,
  ) async {
    const svgAssets = [
      'assets/art/tilapia.svg',
      'assets/art/leaf.svg',
      'assets/art/logo.svg',
      'assets/art/role_grower.svg',
      'assets/art/role_buyer.svg',
      'assets/art/nav_home.svg',
      'assets/art/nav_sell.svg',
      'assets/art/nav_orders.svg',
      'assets/art/nav_market.svg',
      'assets/art/icon_camera.svg',
      'assets/art/icon_truck.svg',
      'assets/art/icon_cash.svg',
    ];
    const pngAssets = [
      'assets/art/kangkung.png',
      'assets/art/lettuce.png',
      'assets/art/catfish.png',
      'assets/art/fish_general.png',
    ];

    for (final path in [...svgAssets, ...pngAssets]) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: 'Empty asset: $path');
    }

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const ProductArt(artKey: 'tilapia', width: 48, height: 48),
                  const ProductArt(artKey: 'kangkung', width: 48, height: 48),
                  const ProductArt(artKey: 'lettuce', width: 48, height: 48),
                  const ProductArt(artKey: 'catfish', width: 48, height: 48),
                  const ProductArt(
                    artKey: 'patin',
                    isFish: true,
                    width: 48,
                    height: 48,
                  ),
                  const ProductArt(
                    artKey: 'spinach',
                    isFish: false,
                    width: 48,
                    height: 48,
                  ),
                  for (final path in svgAssets)
                    SvgPicture.asset(path, width: 24, height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ProductArt), findsNWidgets(6));
  });

  testWidgets('Fish art swims only when motion is enabled', (
    WidgetTester tester,
  ) async {
    const fish = ProductArt(
      artKey: 'patin',
      isFish: true,
      width: 48,
      height: 48,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: fish)),
      ),
    );
    expect(find.byType(SwimmingFish), findsOneWidget);
    await tester.pump(AppMotion.fishCycle);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: Center(child: fish)),
        ),
      ),
    );
    expect(find.byType(SwimmingFish), findsNothing);
  });

  testWidgets(
    'Kangkung sways and lettuce breathes with reduced motion support',
    (WidgetTester tester) async {
      const plants = [
        ProductArt(artKey: 'kangkung', width: 48, height: 48),
        ProductArt(artKey: 'lettuce', width: 48, height: 48),
      ];
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Column(children: plants)),
        ),
      );
      final styles = tester
          .widgetList<PlantMotion>(find.byType(PlantMotion))
          .map((motion) => motion.style)
          .toList();
      expect(styles, [PlantMotionStyle.sway, PlantMotionStyle.breathe]);
      await tester.pump(AppMotion.plantCycle);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: Column(children: plants)),
          ),
        ),
      );
      expect(find.byType(PlantMotion), findsNothing);
    },
  );
}
