import '../../../core/mock/mock_store.dart';
import '../models/order.dart';
import '../models/order_draft.dart';
import 'order_repository.dart';

class MockOrderRepository implements OrderRepository {
  MockOrderRepository(this.store);

  final MockStore store;
  int _nextOrderNumber = 42;
  final Map<String, Order> _placedByRequestId = {};
  final Map<String, Future<Order>> _inFlightByRequestId = {};

  @override
  Stream<List<Order>> watchForBuyer(String buyerId) {
    return store.watchOrders().map(
      (orders) => [
        for (final order in orders)
          if (order.buyerId == buyerId) order,
      ],
    );
  }

  @override
  Stream<List<Order>> watchForGrower(String growerId) {
    return store.watchOrders().map((orders) {
      return [
        for (final order in orders)
          if (_productOwnedBy(order.productId, growerId)) order,
      ];
    });
  }

  @override
  Stream<Order?> watch(String id) {
    return store.watchOrders().map((orders) {
      for (final order in orders) {
        if (order.id == id) return order;
      }
      return null;
    });
  }

  bool _productOwnedBy(String productId, String growerId) {
    return store.findProduct(productId)?.growerId == growerId;
  }

  @override
  Future<Order> place(OrderDraft draft) {
    final requestId = draft.idempotencyKey;
    if (requestId == null || requestId.isEmpty) {
      return _place(draft);
    }

    final placed = _placedByRequestId[requestId];
    if (placed != null) return Future.value(placed);

    final inFlight = _inFlightByRequestId[requestId];
    if (inFlight != null) return inFlight;

    final placement = _place(draft).then((order) {
      _placedByRequestId[requestId] = order;
      return order;
    });
    _inFlightByRequestId[requestId] = placement;
    return placement.whenComplete(() {
      _inFlightByRequestId.remove(requestId);
    });
  }

  Future<Order> _place(OrderDraft draft) async {
    return store.api.write('orders.place', () {
      if (draft.qty < 1) {
        throw ArgumentError.value(
          draft.qty,
          'qty',
          'Quantity must be at least 1',
        );
      }
      final product = store.findProduct(draft.productId);
      if (product == null) {
        throw StateError('Product ${draft.productId} not found');
      }
      if (draft.qty > product.stock) {
        throw StateError('Requested quantity exceeds available stock');
      }

      final order = Order(
        id: 'AQP-${_nextOrderNumber.toString().padLeft(4, '0')}',
        buyerId: draft.buyerId,
        productId: draft.productId,
        qty: draft.qty,
        unitPrice: draft.unitPrice,
        method: draft.method,
        status: OrderStatus.pending,
        scheduledAt: draft.scheduledAt,
        address: draft.address,
        createdAt: DateTime.now(),
      );
      _nextOrderNumber++;
      store.commitOrders([...store.orders, order]);
      return order;
    });
  }

  @override
  Future<void> accept(String id) async {
    await store.api.write('orders.accept', () {
      final order = _findOrder(id);
      if (order.status != OrderStatus.pending) return;

      final product = store.findProduct(order.productId);
      if (product == null) {
        throw StateError('Product ${order.productId} not found');
      }
      if (product.stock < order.qty) {
        throw StateError('Not enough stock to accept order');
      }

      store.replaceProduct(product.copyWith(stock: product.stock - order.qty));
      store.replaceOrder(order.copyWith(status: OrderStatus.accepted));
    });
  }

  @override
  Future<void> reject(String id) async {
    await store.api.write('orders.reject', () {
      final order = _findOrder(id);
      if (order.status != OrderStatus.pending) return;
      store.replaceOrder(order.copyWith(status: OrderStatus.rejected));
    });
  }

  Order _findOrder(String id) {
    for (final order in store.orders) {
      if (order.id == id) return order;
    }
    throw StateError('Order $id not found');
  }
}
