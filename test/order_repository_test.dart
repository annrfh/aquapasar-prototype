import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/orders/data/mock_order_repository.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockStore store;
  late MockOrderRepository repository;

  setUp(() {
    store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    repository = MockOrderRepository(store);
  });

  test('place validates quantity and does not deduct stock', () async {
    await expectLater(
      repository.place(
        const OrderDraft(
          buyerId: 'siti',
          productId: 't',
          qty: 0,
          unitPrice: 14,
          method: OrderMethod.delivery,
          address: 'Test address',
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.place(
        const OrderDraft(
          buyerId: 'siti',
          productId: 't',
          qty: 19,
          unitPrice: 14,
          method: OrderMethod.delivery,
          address: 'Test address',
        ),
      ),
      throwsA(isA<StateError>()),
    );

    final order = await repository.place(
      const OrderDraft(
        buyerId: 'siti',
        productId: 't',
        qty: 2,
        unitPrice: 14,
        method: OrderMethod.delivery,
        address: 'Test address',
      ),
    );

    expect(order.id, 'AQP-0042');
    expect(order.status, OrderStatus.pending);
    expect(store.findProduct('t')?.stock, 18);

    final second = await repository.place(
      const OrderDraft(
        buyerId: 'kafe',
        productId: 't',
        qty: 1,
        unitPrice: 14,
        method: OrderMethod.pickup,
        address: 'Test address',
      ),
    );
    expect(second.id, 'AQP-0043');
  });

  test(
    'accept rechecks stock, deducts, and repeated calls change nothing',
    () async {
      await repository.accept('AQP-0041');

      expect(store.findProduct('t')?.stock, 13);
      expect(
        store.orders.firstWhere((order) => order.id == 'AQP-0041').status,
        OrderStatus.accepted,
      );

      await repository.accept('AQP-0041');
      expect(store.findProduct('t')?.stock, 13);

      store.replaceProduct(store.findProduct('t')!.copyWith(stock: 0));
      await expectLater(
        repository.place(
          const OrderDraft(
            buyerId: 'siti',
            productId: 't',
            qty: 1,
            unitPrice: 14,
            method: OrderMethod.delivery,
            address: 'Test address',
          ),
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('accept failure leaves the order and stock unchanged', () async {
    store.api.failNext('orders.accept');

    await expectLater(repository.accept('AQP-0041'), throwsA(isA<Exception>()));

    expect(store.findProduct('t')?.stock, 18);
    expect(
      store.orders.firstWhere((order) => order.id == 'AQP-0041').status,
      OrderStatus.pending,
    );
  });

  test('accept rejects if stock falls below the pending quantity', () async {
    store.replaceProduct(store.findProduct('t')!.copyWith(stock: 4));

    await expectLater(
      repository.accept('AQP-0041'),
      throwsA(isA<StateError>()),
    );

    expect(store.findProduct('t')?.stock, 4);
    expect(
      store.orders.firstWhere((order) => order.id == 'AQP-0041').status,
      OrderStatus.pending,
    );
  });

  test('only pending orders can be accepted or rejected', () async {
    await repository.reject('AQP-0041');
    expect(
      store.orders.firstWhere((order) => order.id == 'AQP-0041').status,
      OrderStatus.rejected,
    );

    await repository.accept('AQP-0041');
    expect(store.findProduct('t')?.stock, 18);

    await repository.reject('AQP-0041');
    await repository.reject('AQP-0038');
    expect(
      store.orders.firstWhere((order) => order.id == 'AQP-0038').status,
      OrderStatus.accepted,
    );
  });
}
