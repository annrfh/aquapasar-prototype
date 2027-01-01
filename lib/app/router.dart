import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/models/role.dart';
import '../features/auth/models/user_account.dart';
import 'providers.dart';
import 'routes.dart';
import 'shells.dart';

String? roleGuardLocation(UserAccount? session, String location) {
  final signedOut = session == null;
  final publicRoute =
      location == AppRoutes.welcome ||
      location == AppRoutes.login ||
      location.startsWith('/register/');

  if (signedOut && !publicRoute) return AppRoutes.welcome;
  if (signedOut) return null;

  if (location.startsWith('/grower/') && session.role != Role.grower) {
    return AppRoutes.buyerMarket;
  }
  if (location.startsWith('/buyer/') && session.role != Role.buyer) {
    return AppRoutes.growerHome;
  }
  if (location == AppRoutes.welcome || location == AppRoutes.login) {
    return session.role == Role.grower
        ? AppRoutes.growerHome
        : AppRoutes.buyerMarket;
  }
  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const PlaceholderScreen('Welcome'),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const PlaceholderScreen('Log in'),
      ),
      GoRoute(
        path: AppRoutes.registerDetails,
        builder: (_, state) => PlaceholderScreen(
          'Register ${state.pathParameters['role']} details',
        ),
      ),
      GoRoute(
        path: AppRoutes.registerPassword,
        builder: (_, state) => PlaceholderScreen(
          'Register ${state.pathParameters['role']} password',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            GrowerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.growerHome,
                builder: (_, _) => const PlaceholderScreen('Grower home'),
              ),
              GoRoute(
                path: AppRoutes.growerSell,
                builder: (_, _) => const PlaceholderScreen('Sell'),
              ),
              GoRoute(
                path: AppRoutes.growerOrders,
                builder: (_, _) => const PlaceholderScreen('Grower orders'),
              ),
              GoRoute(
                path: AppRoutes.growerSellReview,
                builder: (_, _) =>
                    const PlaceholderScreen('Review and publish'),
              ),
              GoRoute(
                path: AppRoutes.growerSellPublished,
                builder: (_, state) => PlaceholderScreen(
                  'Published ${state.pathParameters['productId']}',
                ),
              ),
              GoRoute(
                path: AppRoutes.growerStall,
                builder: (_, _) => const PlaceholderScreen('My stall'),
              ),
              GoRoute(
                path: AppRoutes.growerStock,
                builder: (_, state) => PlaceholderScreen(
                  'Update stock ${state.pathParameters['productId']}',
                ),
              ),
              GoRoute(
                path: AppRoutes.growerOrderDetail,
                builder: (_, state) => PlaceholderScreen(
                  'Grower order ${state.pathParameters['orderId']}',
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            BuyerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.buyerMarket,
                builder: (_, _) => const PlaceholderScreen('Buyer market'),
              ),
              GoRoute(
                path: AppRoutes.buyerOrders,
                builder: (_, _) => const PlaceholderScreen('My orders'),
              ),
              GoRoute(
                path: AppRoutes.buyerProduct,
                builder: (_, state) => PlaceholderScreen(
                  'Product ${state.pathParameters['productId']}',
                ),
              ),
              GoRoute(
                path: AppRoutes.buyerCheckout,
                builder: (_, _) => const PlaceholderScreen('Checkout'),
              ),
              GoRoute(
                path: AppRoutes.buyerSent,
                builder: (_, state) => PlaceholderScreen(
                  'Order sent ${state.pathParameters['orderId']}',
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.unknown,
        builder: (_, _) => const UnknownRouteScreen(),
      ),
    ],
    errorBuilder: (_, _) => const UnknownRouteScreen(),
    redirect: (_, state) async {
      final session = await auth.watchSession().first;
      return roleGuardLocation(session, state.uri.path);
    },
  );
});
