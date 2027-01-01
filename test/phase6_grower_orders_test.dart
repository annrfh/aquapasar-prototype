import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/orders/controllers/grower_orders_controller.dart';
import 'package:aqua_pasar__flutter_app/features/orders/data/mock_order_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/screens/grower_orders_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'grower controller separates active orders and excludes rejected',
    () async {
      final store = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
      final repository = MockOrderRepository(store);
      final controller = GrowerOrdersController(
        growerId: 'ahmad',
        orderRepository: repository,
      );

      await repository.reject('AQP-0041');
      await Future<void>.delayed(Duration.zero);

      expect(controller.newOrders, isEmpty);
      expect(controller.acceptedOrders, hasLength(1));

      controller.dispose();
    },
  );

  testWidgets('grower orders screen shows live sections', (tester) async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    store.setSession(
      store.accounts.firstWhere((account) => account.id == 'ahmad'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [mockStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: GrowerOrdersScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('● New'), findsOneWidget);
    expect(find.text('✓ Accepted'), findsOneWidget);
    expect(find.textContaining('new,'), findsWidgets);
  });
}
