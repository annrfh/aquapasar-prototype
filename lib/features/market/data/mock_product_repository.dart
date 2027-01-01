import 'dart:async';

import '../../../core/mock/mock_store.dart';
import '../models/product.dart';
import '../models/product_draft.dart';
import 'product_repository.dart';

class MockProductRepository implements ProductRepository {
  MockProductRepository(this.store);

  final MockStore store;
  int _publishedSequence = 0;

  @override
  Stream<List<Product>> watchAll() => store.watchProducts();

  @override
  Stream<List<Product>> watchByGrower(String growerId) {
    return store.watchProducts().map(
      (products) => [
        for (final product in products)
          if (product.growerId == growerId) product,
      ],
    );
  }

  @override
  Stream<Product?> watch(String id) {
    return store.watchProducts().map((products) {
      for (final product in products) {
        if (product.id == id) return product;
      }
      return null;
    });
  }

  @override
  Future<Product> publish(ProductDraft draft) async {
    return store.api.write('market.publish', () {
      _publishedSequence++;
      final id =
          'p${draft.growerId}-${DateTime.now().microsecondsSinceEpoch}-$_publishedSequence';
      final stock = draft.stock < 0 ? 0 : draft.stock;
      final product = Product(
        id: id,
        name: draft.name,
        type: draft.type,
        art: draft.art,
        price: draft.price,
        unit: draft.unit,
        stock: stock,
        growerId: draft.growerId,
        harvestedOn: draft.harvestedOn,
      );
      store.commitProducts([product, ...store.products]);
      return product;
    });
  }

  @override
  Future<void> updateStock(String id, int stock, DateTime harvestedOn) async {
    await store.api.write('market.updateStock', () {
      final product = store.findProduct(id);
      if (product == null) {
        throw StateError('Product $id not found');
      }
      store.replaceProduct(
        product.copyWith(
          stock: stock < 0 ? 0 : stock,
          harvestedOn: harvestedOn,
        ),
      );
    });
  }
}
