import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/market/data/mock_product_repository.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockStore store;
  late MockProductRepository repository;

  setUp(() {
    store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    repository = MockProductRepository(store);
  });

  test(
    'publish gives unique IDs and watchByGrower filters the store',
    () async {
      final validDraft = ProductDraft(
        name: 'New lettuce',
        type: ProductType.vegetable,
        art: 'lettuce',
        price: 7,
        unit: ProductUnit.kg,
        stock: 9,
        growerId: 'ahmad',
        harvestedOn: DateTime(2026, 11, 12),
      );
      final first = await repository.publish(validDraft);
      final second = await repository.publish(validDraft);

      expect(first.id, isNot(second.id));
      expect(store.products.length, 7);

      final ahmadProducts = await repository.watchByGrower('ahmad').first;
      expect(ahmadProducts.length, 5);
    },
  );

  test('stock cannot go below zero and update is streamed', () async {
    await repository.updateStock('t', -4, DateTime(2026, 11, 12));

    expect(store.findProduct('t')!.stock, 0);
    expect(
      await repository.watch('t').first,
      isA<Product>().having((product) => product.stock, 'stock', 0),
    );
  });

  test('failed publish changes no product state', () async {
    store.api.failNext('market.publish');
    await expectLater(
      repository.publish(
        ProductDraft(
          name: 'Failed',
          type: ProductType.fish,
          art: 'tilapia',
          price: 10,
          unit: ProductUnit.kg,
          stock: 5,
          growerId: 'ahmad',
          harvestedOn: DateTime(2026, 11, 12),
        ),
      ),
      throwsA(isA<Exception>()),
    );
    expect(store.products.length, 5);
  });
}
