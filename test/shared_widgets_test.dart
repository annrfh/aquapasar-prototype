import 'dart:ui' as ui;

import 'package:aqua_pasar__flutter_app/core/theme/app_theme.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_button.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_header.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_page.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/app_text_field.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/buyer_nav_bar.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/choice_chip_row.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/grower_nav_bar.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/order_progress.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/product_row.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/quantity_stepper.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/scallop_edge.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/state_views.dart';
import 'package:aqua_pasar__flutter_app/shared/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'ScallopEdgePainter keeps its circular edges within its height',
    () async {
      final recorder = ui.PictureRecorder();
      const size = ui.Size(78, 18);
      const color = ui.Color(0xFF0A545B);

      const ScallopEdgePainter(color: color).paint(ui.Canvas(recorder), size);
      final image = await recorder.endRecording().toImage(78, 18);
      final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();

      final data = pixels!;
      int alphaAt(int x, int y) => data.getUint8((y * 78 + x) * 4 + 3);

      expect(alphaAt(27, 17), 0);
      expect(alphaAt(19, 17), greaterThan(0));
    },
  );

  testWidgets('AppButton shows spinner and blocks taps while loading', (
    WidgetTester tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppButton(
            label: 'Publish',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Publish'), findsNothing);

    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(taps, 0);
  });

  testWidgets('AppButton fires when enabled and ignores taps when disabled', (
    WidgetTester tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              AppButton(label: 'Enabled', onPressed: () => taps++),
              const AppButton(label: 'Disabled', onPressed: null),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enabled'));
    await tester.tap(find.text('Disabled'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('AppButton scales while pressed unless animations are disabled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppButton(label: 'Press', onPressed: () {}),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Press')),
    );
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find.descendant(
              of: find.byType(AppButton),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale,
      0.97,
    );
    await gesture.up();
    await tester.pump();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: AppButton(label: 'Reduced', onPressed: () {}),
          ),
        ),
      ),
    );
    final reducedGesture = await tester.startGesture(
      tester.getCenter(find.text('Reduced')),
    );
    await tester.pump();
    expect(
      tester
          .widget<AnimatedScale>(
            find.descendant(
              of: find.byType(AppButton),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale,
      1,
    );
    await reducedGesture.up();
  });

  testWidgets('Pulsing AppButton disables its loop for reduced motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppButton(label: 'New order', pulsing: true, onPressed: () {}),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(ScaleTransition),
      ),
      findsNWidgets(2),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: AppButton(
              label: 'New order',
              pulsing: true,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(ScaleTransition),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'AppPage staggers content and skips entrance with reduced motion',
    (WidgetTester tester) async {
      Widget page() => MaterialApp(
        theme: AppTheme.light,
        home: AppPage(
          body: const Column(children: [Text('First'), Text('Second')]),
        ),
      );

      await tester.pumpWidget(page());
      expect(find.byType(AnimatedOpacity), findsNWidgets(2));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: AppPage(
              body: const Column(children: [Text('First'), Text('Second')]),
            ),
          ),
        ),
      );
      expect(find.byType(AnimatedOpacity), findsNothing);
    },
  );

  testWidgets('QuantityStepper enforces min and max bounds', (
    WidgetTester tester,
  ) async {
    var value = 1;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: QuantityStepper(
                value: value,
                min: 1,
                max: 2,
                displayValue: '$value kg',
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          );
        },
      ),
    );

    // At min = 1, decrement must be blocked.
    await tester.tap(find.text('−'));
    await tester.pump();
    expect(value, 1);

    // Increment to max = 2 works.
    await tester.tap(find.text('+ Add'));
    await tester.pump();
    expect(value, 2);
    expect(find.text('2 kg'), findsOneWidget);

    // At max = 2, increment must be blocked.
    await tester.tap(find.text('+ Add'));
    await tester.pump();
    expect(value, 2);

    // Decrement back to min = 1 works.
    await tester.tap(find.text('−'));
    await tester.pump();
    expect(value, 1);
  });

  testWidgets('GrowerNavBar updates selection including raised Sell button', (
    WidgetTester tester,
  ) async {
    GrowerTab? tapped;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.home,
            onSelected: (tab) => tapped = tab,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Sell'));
    expect(tapped, GrowerTab.sell);

    await tester.tap(find.text('Orders'));
    expect(tapped, GrowerTab.orders);

    await tester.tap(find.text('Home'));
    expect(tapped, GrowerTab.home);
  });

  testWidgets('Grower Sell selected button has no activation ring', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.sell,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final sellButton = find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox || widget.decoration is! BoxDecoration) {
        return false;
      }
      final decoration = widget.decoration as BoxDecoration;
      return decoration.gradient != null;
    });
    final selectedSell = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == 'Sell' &&
          widget.properties.selected == true,
    );
    expect(sellButton, findsOneWidget);
    expect(
      (tester.widget<DecoratedBox>(sellButton).decoration as BoxDecoration)
          .border,
      isNull,
    );
    expect(selectedSell, findsOneWidget);
  });

  testWidgets('BuyerNavBar updates selection between Market and My orders', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 430.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      BuyerTab? tapped;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 900),
              textScaler: const TextScaler.linear(1.3),
            ),
            child: Scaffold(
              bottomNavigationBar: BuyerNavBar(
                currentTab: BuyerTab.market,
                onSelected: (tab) => tapped = tab,
              ),
            ),
          ),
        ),
      );

      final tappableInkWells = tester
          .widgetList<InkWell>(find.byType(InkWell))
          .where((inkWell) => inkWell.onTap != null);
      for (final inkWell in tappableInkWells) {
        final rect = tester.getRect(find.byWidget(inkWell));
        expect(rect.width, greaterThanOrEqualTo(48), reason: 'Width $width');
        expect(rect.height, greaterThanOrEqualTo(48), reason: 'Width $width');
      }

      await tester.tap(find.text('My orders'));
      expect(tapped, BuyerTab.orders);

      await tester.tap(find.text('Market'));
      expect(tapped, BuyerTab.market);
    }
  });

  testWidgets('Shared widgets render without overflow at 320 and 430 dp', (
    WidgetTester tester,
  ) async {
    for (final width in [320.0, 430.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 900),
              textScaler: const TextScaler.linear(1.3),
            ),
            child: AppPage(
              header: AppHeader(
                title: 'Header title',
                subtitle: 'Subtitle text',
                onBack: () {},
              ),
              bottomNavigationBar: GrowerNavBar(
                currentTab: GrowerTab.sell,
                onSelected: (_) {},
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppTextField(label: 'Field', hintText: 'Hint'),
                  const SizedBox(height: 12),
                  ChoiceChipRow<int>(
                    options: const [
                      ChoiceChipOption(value: 0, label: 'All'),
                      ChoiceChipOption(value: 1, label: 'Fish'),
                      ChoiceChipOption(value: 2, label: 'Veg'),
                    ],
                    selectedValue: 0,
                    onSelected: (_) {},
                  ),
                  const SizedBox(height: 12),
                  QuantityStepper(
                    value: 5,
                    min: 0,
                    max: 10,
                    displayValue: '5 kg',
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 12),
                  const StatusChip(
                    label: 'New order',
                    tone: StatusChipTone.error,
                    showDot: true,
                  ),
                  const SizedBox(height: 12),
                  const ProductRow(
                    artKey: 'tilapia',
                    isFish: true,
                    title: 'Item name',
                    subtitle: 'Seller · 8 km',
                    trailingText: 'RM 14 / kg',
                    onTap: _noop,
                  ),
                  const SizedBox(height: 12),
                  const OrderProgress(stage: OrderProgressStage.accepted),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Confirm',
                    variant: AppButtonVariant.coral,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  const AppLoadingView(message: 'Loading'),
                  AppEmptyView(
                    title: 'Nothing here',
                    actionLabel: 'Add item',
                    onAction: _noop,
                  ),
                  AppErrorView(title: 'Oops', onRetry: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Overflow at width $width',
      );

      final tappableInkWells = tester
          .widgetList<InkWell>(find.byType(InkWell))
          .where((inkWell) => inkWell.onTap != null);
      for (final inkWell in tappableInkWells) {
        final rect = tester.getRect(find.byWidget(inkWell));
        expect(rect.width, greaterThanOrEqualTo(48), reason: 'Width $width');
        expect(rect.height, greaterThanOrEqualTo(48), reason: 'Width $width');
      }
      final fieldSize = tester.getSize(find.byType(TextField));
      expect(fieldSize.width, greaterThanOrEqualTo(48));
      expect(fieldSize.height, greaterThanOrEqualTo(48));

      // Verify nav InkWell hit targets are >=48 dp and do not overlap Sell.
      final homeRect = tester.getRect(
        find.ancestor(of: find.text('Home'), matching: find.byType(InkWell)),
      );
      final sellRect = tester.getRect(
        find.ancestor(of: find.text('Sell'), matching: find.byType(InkWell)),
      );
      final ordersRect = tester.getRect(
        find.ancestor(of: find.text('Orders'), matching: find.byType(InkWell)),
      );
      expect(homeRect.height, greaterThanOrEqualTo(48));
      expect(sellRect.height, greaterThanOrEqualTo(48));
      expect(ordersRect.height, greaterThanOrEqualTo(48));
      expect(homeRect.right, lessThanOrEqualTo(sellRect.left));
      expect(sellRect.right, lessThanOrEqualTo(ordersRect.left));
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets(
    'AppPage keeps navigation behind keyboard and extends scrolling',
    (WidgetTester tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 800),
              viewInsets: EdgeInsets.only(bottom: 300),
            ),
            child: AppPage(
              body: const Column(
                children: [
                  SizedBox(height: 620),
                  TextField(key: ValueKey('keyboard-field')),
                ],
              ),
              bottomNavigationBar: const SizedBox(
                key: ValueKey('keyboard-navigation'),
                height: 80,
                child: Center(child: Text('Navigation')),
              ),
            ),
          ),
        ),
      );

      final navRect = tester.getRect(
        find.byKey(const ValueKey('keyboard-navigation')),
      );
      expect(navRect.bottom, closeTo(800, 1));
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).resizeToAvoidBottomInset,
        isFalse,
      );
      expect(
        tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .padding,
        const EdgeInsets.only(bottom: 300),
      );
    },
  );
}

void _noop() {}
