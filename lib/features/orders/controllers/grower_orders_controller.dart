import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/order_repository.dart';
import '../models/order.dart';

class GrowerOrdersController extends ChangeNotifier {
  GrowerOrdersController({
    required this.growerId,
    required this.orderRepository,
  }) {
    _subscription = orderRepository.watchForGrower(growerId).listen((orders) {
      _orders = [...orders];
      _loading = false;
      notifyListeners();
    });
  }

  final String growerId;
  final OrderRepository orderRepository;
  late final StreamSubscription<List<Order>> _subscription;

  List<Order> _orders = [];
  bool _loading = true;

  bool get loading => _loading;

  List<Order> get newOrders => [
    for (final order in _orders)
      if (order.status == OrderStatus.pending) order,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Order> get acceptedOrders => [
    for (final order in _orders)
      if (order.status == OrderStatus.accepted) order,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
