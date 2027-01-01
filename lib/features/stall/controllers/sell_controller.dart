import 'package:flutter/foundation.dart';

import '../../market/models/product.dart';
import '../../market/models/product_draft.dart';

enum SellCategory { fish, vegetables }

class SellProductOption {
  const SellProductOption({
    required this.name,
    required this.price,
    required this.unit,
    required this.art,
  });

  final String name;
  final double price;
  final ProductUnit unit;
  final String art;
}

class SellController extends ChangeNotifier {
  SellController({this.growerId = 'ahmad', ProductDraft? initialDraft}) {
    if (initialDraft != null) {
      _category = initialDraft.type == ProductType.fish
          ? SellCategory.fish
          : SellCategory.vegetables;
      _selectedName = initialDraft.name;
      _priceText = initialDraft.price.toStringAsFixed(2);
      _quantity = initialDraft.stock;
      _priceManuallyEdited = true;
    }
  }

  final String growerId;

  static const fishOptions = <SellProductOption>[
    SellProductOption(
      name: 'Red tilapia',
      price: 14,
      unit: ProductUnit.kg,
      art: 'tilapia',
    ),
    SellProductOption(
      name: 'Keli',
      price: 11,
      unit: ProductUnit.kg,
      art: 'catfish',
    ),
    SellProductOption(
      name: 'Patin',
      price: 10,
      unit: ProductUnit.kg,
      art: 'fish_general',
    ),
  ];

  static const vegetableOptions = <SellProductOption>[
    SellProductOption(
      name: 'Kangkung',
      price: 2.5,
      unit: ProductUnit.bunch,
      art: 'kangkung',
    ),
    SellProductOption(
      name: 'Lettuce',
      price: 9,
      unit: ProductUnit.kg,
      art: 'lettuce',
    ),
    SellProductOption(
      name: 'Spinach',
      price: 3,
      unit: ProductUnit.kg,
      art: 'leaf',
    ),
  ];

  SellCategory _category = SellCategory.fish;
  String _selectedName = 'Red tilapia';
  String _priceText = '14.00';
  int _quantity = 18;
  bool _priceManuallyEdited = false;
  String? _priceError;

  SellCategory get category => _category;
  String get selectedName => _selectedName;
  String get priceText => _priceText;
  int get quantity => _quantity;
  String? get priceError => _priceError;

  List<SellProductOption> get options =>
      _category == SellCategory.fish ? fishOptions : vegetableOptions;

  SellProductOption get selectedOption => options.firstWhere(
    (option) => option.name == _selectedName,
    orElse: () => options.first,
  );

  void setCategory(SellCategory category) {
    if (_category == category) return;
    _category = category;
    _selectedName = options.first.name;
    _priceText = selectedOption.price.toStringAsFixed(2);
    _priceManuallyEdited = false;
    _priceError = null;
    notifyListeners();
  }

  void setSelectedName(String name) {
    if (_selectedName == name) return;
    _selectedName = name;
    _priceText = selectedOption.price.toStringAsFixed(2);
    _priceManuallyEdited = false;
    _priceError = null;
    notifyListeners();
  }

  void setPriceText(String value) {
    _priceText = value;
    _priceManuallyEdited = true;
    _priceError = null;
    notifyListeners();
  }

  void setQuantity(int value) {
    if (value < 1) value = 1;
    if (_quantity == value) return;
    _quantity = value;
    notifyListeners();
  }

  bool get isPriceValid {
    final parsed = double.tryParse(_priceText.trim());
    return parsed != null && parsed > 0;
  }

  String? validatePrice() {
    if (isPriceValid) {
      _priceError = null;
      return null;
    }
    _priceError = 'Price must be a number above 0';
    notifyListeners();
    return _priceError;
  }

  bool get canContinue => isPriceValid && _quantity >= 1;

  bool get priceManuallyEdited => _priceManuallyEdited;

  double get price => double.parse(_priceText.trim());

  ProductDraft buildDraft({required DateTime harvestedOn}) {
    if (!canContinue) {
      throw ArgumentError('Sell draft is incomplete');
    }
    final option = selectedOption;
    return ProductDraft(
      name: option.name,
      type: _category == SellCategory.fish
          ? ProductType.fish
          : ProductType.vegetable,
      art: option.art,
      price: price,
      unit: option.unit,
      stock: _quantity,
      growerId: growerId,
      harvestedOn: harvestedOn,
    );
  }
}
