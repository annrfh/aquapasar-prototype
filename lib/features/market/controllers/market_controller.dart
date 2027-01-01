import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

enum MarketFilter { all, fish, vegetables }

class MarketController extends ChangeNotifier {
  MarketController(this.repository) {
    _subscription = repository.watchAll().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  final ProductRepository repository;
  late final StreamSubscription<List<Product>> _subscription;

  List<Product> _products = [];
  String _search = '';
  MarketFilter _filter = MarketFilter.all;
  bool _disposed = false;

  String get search => _search;
  MarketFilter get filter => _filter;
  List<Product> get products => List.unmodifiable(_filteredProducts);

  List<Product> get _filteredProducts {
    final query = _search.trim().toLowerCase();
    return [
      for (final product in _products)
        if ((query.isEmpty || product.name.toLowerCase().contains(query)) &&
            (_filter == MarketFilter.all ||
                (_filter == MarketFilter.fish &&
                    product.type == ProductType.fish) ||
                (_filter == MarketFilter.vegetables &&
                    product.type == ProductType.vegetable)))
          product,
    ];
  }

  void setSearch(String value) {
    if (_search == value) return;
    _search = value;
    notifyListeners();
  }

  void setFilter(MarketFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
