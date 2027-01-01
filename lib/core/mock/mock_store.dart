import 'dart:async';

import '../../features/auth/models/role.dart';
import '../../features/auth/models/user_account.dart';
import '../../features/market/models/product.dart';
import '../../features/orders/models/order.dart';
import 'mock_api.dart';
import 'seed.dart';

class MockStore {
  MockStore({MockApi? api}) : api = api ?? MockApi() {
    _accounts = seedAccounts();
    _products = seedProducts();
    _orders = seedOrders();
  }

  final MockApi api;

  late List<UserAccount> _accounts;
  late List<Product> _products;
  late List<Order> _orders;
  UserAccount? _session;

  final Map<String, StreamController<List<UserAccount>>> _accountControllers =
      {};
  final Map<String, StreamController<List<Product>>> _productControllers = {};
  final Map<String, StreamController<List<Order>>> _orderControllers = {};
  StreamController<UserAccount?>? _sessionController;

  List<UserAccount> get accounts => List.unmodifiable(_accounts);
  List<Product> get products => List.unmodifiable(_products);
  List<Order> get orders => List.unmodifiable(_orders);
  UserAccount? get session => _session;

  Stream<List<UserAccount>> watchAccounts() {
    return _delayedListController(
      'accounts',
      () => accounts,
      _accountControllers,
    );
  }

  Stream<List<Product>> watchProducts() {
    return _delayedListController(
      'products',
      () => products,
      _productControllers,
    );
  }

  Stream<List<Order>> watchOrders() {
    return _delayedListController('orders', () => orders, _orderControllers);
  }

  Stream<UserAccount?> watchSession() {
    _sessionController ??= StreamController<UserAccount?>.broadcast(
      onListen: () {
        Future<void>.delayed(api.readDelay, () {
          if (!(_sessionController?.isClosed ?? true)) {
            _sessionController!.add(_session);
          }
        });
      },
    );
    return _sessionController!.stream;
  }

  Stream<T> _delayedListController<T>(
    String key,
    T Function() snapshot,
    Map<String, StreamController<T>> controllers,
  ) {
    final controller = controllers.putIfAbsent(
      key,
      StreamController<T>.broadcast,
    );
    return Stream<T>.multi((multi) {
      final subscription = controller.stream.listen(
        multi.add,
        onError: multi.addError,
        onDone: multi.close,
      );
      multi.onCancel = subscription.cancel;
      Future<void>.delayed(api.readDelay, () {
        if (!multi.isClosed) multi.add(snapshot());
      });
    });
  }

  void commitAccounts(List<UserAccount> accounts) {
    _accounts = List.of(accounts);
    for (final controller in _accountControllers.values) {
      if (!controller.isClosed) controller.add(accounts);
    }
  }

  void commitProducts(List<Product> products) {
    _products = List.of(products);
    for (final controller in _productControllers.values) {
      if (!controller.isClosed) controller.add(this.products);
    }
  }

  void commitOrders(List<Order> orders) {
    _orders = List.of(orders);
    for (final controller in _orderControllers.values) {
      if (!controller.isClosed) controller.add(this.orders);
    }
  }

  void setSession(UserAccount? account) {
    _session = account;
    if (_sessionController != null && !_sessionController!.isClosed) {
      _sessionController!.add(account);
    }
  }

  UserAccount? findAccount(String phone, Role role) {
    for (final account in _accounts) {
      if (account.phone == phone && account.role == role) return account;
    }
    return null;
  }

  Product? findProduct(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  void replaceProduct(Product product) {
    commitProducts([
      for (final current in _products)
        if (current.id == product.id) product else current,
    ]);
  }

  void replaceOrder(Order order) {
    commitOrders([
      for (final current in _orders)
        if (current.id == order.id) order else current,
    ]);
  }
}
