import 'dart:async';

import '../../features/auth/models/role.dart';
import '../../features/auth/models/user_account.dart';
import '../../features/market/models/product.dart';
import '../../features/orders/models/order.dart';
import 'mock_api.dart';
import 'session_persistence.dart';
import 'seed.dart';

class MockStore {
  MockStore({MockApi? api, SessionPersistence? sessionPersistence})
    : api = api ?? MockApi(),
      sessionPersistence = sessionPersistence ?? MemorySessionPersistence() {
    _accounts = seedAccounts();
    _products = seedProducts();
    _orders = seedOrders();
    _seededAccountIds = _accounts.map((account) => account.id).toSet();
  }

  final MockApi api;
  final SessionPersistence sessionPersistence;

  late List<UserAccount> _accounts;
  late List<Product> _products;
  late List<Order> _orders;
  late Set<String> _seededAccountIds;
  UserAccount? _session;
  Future<void>? _restoreSessionFuture;
  int _sessionRevision = 0;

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
    _sessionController ??= StreamController<UserAccount?>.broadcast();
    return Stream<UserAccount?>.multi((multi) {
      final subscription = _sessionController!.stream.listen(
        multi.add,
        onError: multi.addError,
        onDone: multi.close,
      );
      multi.onCancel = subscription.cancel;
      _restoreSession().then(
        (_) {
          if (!multi.isClosed) multi.add(_session);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!multi.isClosed) multi.addError(error, stackTrace);
        },
      );
    });
  }

  Future<void> _restoreSession() => _restoreSessionFuture ??= () async {
    final accountId = await sessionPersistence.readAccountId();
    if (_sessionRevision != 0 || accountId == null) return;
    for (final account in _accounts) {
      if (account.id == accountId) {
        _session = account;
        _sessionRevision++;
        return;
      }
    }
    await sessionPersistence.writeAccountId(null);
  }();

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
    _sessionRevision++;
    _session = account;
    if (_sessionController != null && !_sessionController!.isClosed) {
      _sessionController!.add(account);
    }
  }

  Future<void> persistSession(UserAccount? account) async {
    final accountId = account != null && _seededAccountIds.contains(account.id)
        ? account.id
        : null;
    await sessionPersistence.writeAccountId(accountId);
    setSession(account);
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
