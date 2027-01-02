import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/mock/mock_store.dart';
import '../core/mock/session_persistence.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/mock_auth_repository.dart';
import '../features/market/data/mock_product_repository.dart';
import '../features/market/data/product_repository.dart';
import '../features/orders/data/mock_order_repository.dart';
import '../features/orders/data/order_repository.dart';

final sessionPersistenceProvider = Provider<SessionPersistence>(
  (ref) => MemorySessionPersistence(),
);

final mockStoreProvider = Provider<MockStore>(
  (ref) => MockStore(sessionPersistence: ref.watch(sessionPersistenceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository(ref.watch(mockStoreProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return MockProductRepository(ref.watch(mockStoreProvider));
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return MockOrderRepository(ref.watch(mockStoreProvider));
});
