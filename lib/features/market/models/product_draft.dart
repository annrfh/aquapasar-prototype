import 'product.dart';

class ProductDraft {
  const ProductDraft({
    required this.name,
    required this.type,
    required this.art,
    required this.price,
    required this.unit,
    required this.stock,
    required this.growerId,
    required this.harvestedOn,
  });

  final String name;
  final ProductType type;
  final String art;
  final double price;
  final ProductUnit unit;
  final int stock;
  final String growerId;
  final DateTime harvestedOn;

  ProductDraft copyWith({
    String? name,
    ProductType? type,
    String? art,
    double? price,
    ProductUnit? unit,
    int? stock,
    String? growerId,
    DateTime? harvestedOn,
  }) {
    return ProductDraft(
      name: name ?? this.name,
      type: type ?? this.type,
      art: art ?? this.art,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      growerId: growerId ?? this.growerId,
      harvestedOn: harvestedOn ?? this.harvestedOn,
    );
  }
}
