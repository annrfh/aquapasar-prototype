import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/mock/mock_store.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/mock_auth_repository.dart';
import '../features/market/data/mock_product_repository.dart';
import '../features/market/data/product_repository.dart';

final mockStoreProvider = Provider<MockStore>((ref) => MockStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository(ref.watch(mockStoreProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return MockProductRepository(ref.watch(mockStoreProvider));
});
