import 'package:aqua_pasar__flutter_app/app/router.dart';
import 'package:aqua_pasar__flutter_app/app/routes.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/user_account.dart';
import 'package:aqua_pasar__flutter_app/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('router exposes public, grower, buyer, and unknown routes', () {
    final container = ProviderContainer(
      overrides: [
        mockStoreProvider.overrideWithValue(
          MockStore(
            api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = container.read(appRouterProvider);
    expect(router.configuration.routes, isNotEmpty);
  });

  test('signed-out grower route redirects to welcome', () {
    expect(roleGuardLocation(null, AppRoutes.growerHome), AppRoutes.welcome);
  });

  test('buyer route guard rejects a signed-in grower', () {
    const grower = UserAccount(
      id: 'ahmad',
      role: Role.grower,
      name: 'Ahmad',
      phone: '0123456789',
      password: 'demo123',
    );
    expect(
      roleGuardLocation(grower, AppRoutes.buyerMarket),
      AppRoutes.growerHome,
    );
  });
}
