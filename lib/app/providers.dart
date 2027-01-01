import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/mock/mock_store.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/mock_auth_repository.dart';

final mockStoreProvider = Provider<MockStore>((ref) => MockStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository(ref.watch(mockStoreProvider));
});
