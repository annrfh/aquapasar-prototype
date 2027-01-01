import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/user_account.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seed matches the Phase 2 reference counts and demo accounts', () {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );

    expect(store.accounts.length, 6);
    expect(store.products.length, 5);
    expect(store.orders.length, 3);
    expect(store.findAccount('0123456789', Role.grower)?.name, 'Ahmad');
    expect(store.findAccount('0134567890', Role.buyer)?.name, 'Siti');

    expect(store.products.map((product) => product.id).toList(), [
      't',
      'k',
      'al',
      'c',
      'l',
    ]);
    expect(store.orders.map((order) => order.id).toList(), [
      'AQP-0041',
      'AQP-0038',
      'AQP-0036',
    ]);
  });

  test(
    'committed account changes emit, failed writes change nothing',
    () async {
      final api = MockApi(readDelay: Duration.zero, writeDelay: Duration.zero);
      final store = MockStore(api: api);
      final initial = store.accounts;

      final future = store.watchAccounts().first;
      await future;

      api.failNext('auth.test');
      await expectLater(
        api.write('auth.test', () {
          store.commitAccounts([
            ...initial,
            UserAccount(
              id: 'test',
              role: Role.grower,
              name: 'Test',
              phone: '0100000000',
              password: 'demo123',
            ),
          ]);
        }),
        throwsA(isA<MockApiException>()),
      );

      expect(store.accounts.length, initial.length);
    },
  );

  test('stream emits every committed product change', () async {
    final store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    final emissions = <int>[];
    final subscription = store.watchProducts().listen(
      (products) => emissions.add(products.length),
    );

    await Future<void>.delayed(Duration.zero);
    final first = store.products.first;
    store.replaceProduct(first.copyWith(stock: 17));
    await Future<void>.delayed(Duration.zero);
    store.replaceProduct(first.copyWith(stock: 16));
    await Future<void>.delayed(Duration.zero);

    expect(emissions, [5, 5, 5]);
    expect(store.products.first.stock, 16);
    await subscription.cancel();
  });

  test(
    'late product stream subscribers receive the current snapshot',
    () async {
      final store = MockStore(
        api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
      );
      final initial = await store.watchProducts().first;
      final product = initial.first;
      store.replaceProduct(product.copyWith(stock: product.stock + 1));

      final lateSnapshot = await store.watchProducts().first;

      expect(lateSnapshot.first.stock, product.stock + 1);
    },
  );
}
