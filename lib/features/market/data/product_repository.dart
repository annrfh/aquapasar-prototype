import '../models/product.dart';
import '../models/product_draft.dart';

abstract class ProductRepository {
  Stream<List<Product>> watchAll();
  Stream<List<Product>> watchByGrower(String growerId);
  Stream<Product?> watch(String id);
  Future<Product> publish(ProductDraft draft);
  Future<void> updateStock(String id, int stock, DateTime harvestedOn);
}
