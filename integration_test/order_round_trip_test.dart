import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/auth/data/mock_auth_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/data/mock_order_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Siti orders tilapia and Ahmad accepts across sessions', () async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    final auth = MockAuthRepository(store);
    final orders = MockOrderRepository(store);

    final siti = store.accounts.firstWhere((account) => account.id == 'siti');
    final ahmad = store.accounts.firstWhere((account) => account.id == 'ahmad');

    await auth.signIn(siti.phone, siti.password, siti.role);
    final accepted = await orders.place(
      const OrderDraft(
        idempotencyKey: 'round-trip-accept',
        buyerId: 'siti',
        productId: 't',
        qty: 2,
        unitPrice: 14,
        method: OrderMethod.delivery,
        address: '12 Jalan Melati, Taman Seri',
      ),
    );
    await auth.signOut();

    await auth.signIn(ahmad.phone, ahmad.password, ahmad.role);
    await orders.accept(accepted.id);
    await orders.accept(accepted.id);
    await auth.signOut();

    await auth.signIn(siti.phone, siti.password, siti.role);

    expect(store.findProduct('t')?.stock, 16);
    expect(
      store.orders.lastWhere((order) => order.id == accepted.id).status,
      OrderStatus.accepted,
    );

    final buyerOrders = await orders.watchForBuyer('siti').first;
    expect(
      buyerOrders.any(
        (order) =>
            order.id == accepted.id && order.status == OrderStatus.accepted,
      ),
      isTrue,
    );
  });

  test(
    'Siti orders tilapia and Ahmad rejects without changing stock',
    () async {
      final store = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
      final auth = MockAuthRepository(store);
      final orders = MockOrderRepository(store);

      final siti = store.accounts.firstWhere((account) => account.id == 'siti');
      final ahmad = store.accounts.firstWhere(
        (account) => account.id == 'ahmad',
      );

      await auth.signIn(siti.phone, siti.password, siti.role);
      final stockBefore = store.findProduct('t')!.stock;
      final rejected = await orders.place(
        const OrderDraft(
          idempotencyKey: 'round-trip-reject',
          buyerId: 'siti',
          productId: 't',
          qty: 2,
          unitPrice: 14,
          method: OrderMethod.pickup,
          address: 'Kolam Ahmad',
        ),
      );
      await auth.signOut();

      await auth.signIn(ahmad.phone, ahmad.password, ahmad.role);
      await orders.reject(rejected.id);
      await orders.reject(rejected.id);
      await auth.signOut();

      await auth.signIn(siti.phone, siti.password, siti.role);

      expect(store.findProduct('t')?.stock, stockBefore);
      expect(
        store.orders.lastWhere((order) => order.id == rejected.id).status,
        OrderStatus.rejected,
      );
    },
  );
}
