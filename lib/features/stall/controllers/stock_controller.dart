import 'package:flutter/foundation.dart';

import '../../market/data/product_repository.dart';
import '../../market/models/product.dart';

enum HarvestDateOption { today, yesterday, twoDaysAgo }

class StockController extends ChangeNotifier {
  StockController({required this.repository, required Product product})
    : _productId = product.id,
      _savedStock = product.stock,
      _stock = product.stock,
      _savedHarvestedOn = product.harvestedOn,
      _harvestedOn = product.harvestedOn;

  final ProductRepository repository;
  final String _productId;

  int _savedStock;
  int _stock;
  DateTime _savedHarvestedOn;
  DateTime _harvestedOn;
  bool _isSaving = false;
  bool _showSoldOutMessage = false;

  int get stock => _stock;
  DateTime get harvestedOn => _harvestedOn;
  bool get isSaving => _isSaving;
  bool get showSoldOutMessage => _showSoldOutMessage;
  bool get hasUnsavedChanges =>
      _stock != _savedStock || !_sameDate(_harvestedOn, _savedHarvestedOn);

  HarvestDateOption? get selectedHarvestDate {
    final today = _today;
    if (_sameDate(_harvestedOn, today)) return HarvestDateOption.today;
    if (_sameDate(_harvestedOn, today.subtract(const Duration(days: 1)))) {
      return HarvestDateOption.yesterday;
    }
    if (_sameDate(_harvestedOn, today.subtract(const Duration(days: 2)))) {
      return HarvestDateOption.twoDaysAgo;
    }
    return null;
  }

  void setStock(int value) {
    final quantity = value < 0 ? 0 : value;
    if (_stock == quantity) return;
    _stock = quantity;
    notifyListeners();
  }

  void selectHarvestDate(HarvestDateOption option) {
    final daysAgo = switch (option) {
      HarvestDateOption.today => 0,
      HarvestDateOption.yesterday => 1,
      HarvestDateOption.twoDaysAgo => 2,
    };
    final selectedDate = _today.subtract(Duration(days: daysAgo));
    if (_sameDate(_harvestedOn, selectedDate)) return;
    _harvestedOn = selectedDate;
    notifyListeners();
  }

  void markSoldOut() {
    setStock(0);
    if (_showSoldOutMessage) return;
    _showSoldOutMessage = true;
    notifyListeners();
  }

  Future<void> save() async {
    if (_isSaving) return;
    _isSaving = true;
    notifyListeners();
    try {
      await repository.updateStock(_productId, _stock, _harvestedOn);
      _savedStock = _stock;
      _savedHarvestedOn = _harvestedOn;
      _showSoldOutMessage = false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void discardChanges() {
    _stock = _savedStock;
    _harvestedOn = _savedHarvestedOn;
    _showSoldOutMessage = false;
    notifyListeners();
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
