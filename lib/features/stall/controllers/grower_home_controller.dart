import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/mock/mock_store.dart';
import '../../market/data/product_repository.dart';
import '../../market/models/product.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/models/order.dart';

class GrowerHomeController extends ChangeNotifier {
  GrowerHomeController({
    required this.growerId,
    required this.store,
    required this.productRepository,
    required this.orderRepository,
  }) {
    _productSubscription = productRepository.watchByGrower(growerId).listen((
      products,
    ) {
      _products = List.of(products);
      notifyListeners();
    });
    _orderSubscription = orderRepository.watchForGrower(growerId).listen((
      orders,
    ) {
      _orders = List.of(orders);
      notifyListeners();
    });
  }

  final String growerId;
  final MockStore store;
  final ProductRepository productRepository;
  final OrderRepository orderRepository;

  late final StreamSubscription<List<Product>> _productSubscription;
  late final StreamSubscription<List<Order>> _orderSubscription;

  List<Product> _products = [];
  List<Order> _orders = [];
  bool _disposed = false;

  List<Product> get products => List.unmodifiable(_products);

  List<Order> get orders => List.unmodifiable(_orders);

  Order? get oldestPendingOrder {
    final pending = _orders
        .where((order) => order.status == OrderStatus.pending)
        .toList();
    if (pending.isEmpty) return null;
    pending.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return pending.first;
  }

  Order? get nextAcceptedPickup {
    final now = DateTime.now();
    final pickups = _orders
        .where(
          (order) =>
              order.status == OrderStatus.accepted &&
              order.method == OrderMethod.pickup &&
              order.scheduledAt != null,
        )
        .toList();
    pickups.sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
    for (final order in pickups) {
      if (!order.scheduledAt!.isBefore(now)) return order;
    }
    return pickups.isEmpty ? null : pickups.last;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_productSubscription.cancel());
    unawaited(_orderSubscription.cancel());
    super.dispose();
  }
}
