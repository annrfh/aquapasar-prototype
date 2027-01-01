import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../market/data/product_repository.dart';
import '../../market/models/product.dart';
import '../data/order_repository.dart';
import '../models/order.dart';

class OrderDecisionController extends ChangeNotifier {
  OrderDecisionController({
    required this.orderId,
    required this.orderRepository,
    required this.productRepository,
  }) {
    _orderSubscription = orderRepository.watch(orderId).listen((order) {
      _order = order;
      if (order != null) {
        _productSubscription?.cancel();
        _productSubscription = productRepository.watch(order.productId).listen((
          product,
        ) {
          _product = product;
          notifyListeners();
        });
      }
      notifyListeners();
    });
  }

  final String orderId;
  final OrderRepository orderRepository;
  final ProductRepository productRepository;

  late final StreamSubscription<Order?> _orderSubscription;
  StreamSubscription<Product?>? _productSubscription;

  Order? _order;
  Product? _product;
  bool _accepting = false;
  bool _rejecting = false;
  String? _errorText;

  Order? get order => _order;
  Product? get product => _product;
  bool get accepting => _accepting;
  bool get rejecting => _rejecting;
  String? get errorText => _errorText;
  bool get hasEnoughStock =>
      _order != null && _product != null && _product!.stock >= _order!.qty;

  Future<bool> accept() async {
    if (_accepting || _order?.status != OrderStatus.pending) return false;
    _accepting = true;
    _errorText = null;
    notifyListeners();
    try {
      await orderRepository.accept(orderId);
      return true;
    } catch (_) {
      _errorText = 'Could not accept the order. Please try again.';
      return false;
    } finally {
      _accepting = false;
      notifyListeners();
    }
  }

  Future<bool> reject() async {
    if (_rejecting || _order?.status != OrderStatus.pending) return false;
    _rejecting = true;
    _errorText = null;
    notifyListeners();
    try {
      await orderRepository.reject(orderId);
      return true;
    } catch (_) {
      _errorText = 'Could not reject the order. Please try again.';
      return false;
    } finally {
      _rejecting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _orderSubscription.cancel();
    _productSubscription?.cancel();
    super.dispose();
  }
}
