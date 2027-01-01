import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/models/role.dart';
import '../features/auth/models/registration_draft.dart';
import '../features/auth/models/user_account.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_details_screen.dart';
import '../features/auth/screens/register_password_screen.dart';
import '../features/auth/screens/welcome_screen.dart';
import '../features/market/screens/market_screen.dart';
import '../features/market/screens/product_screen.dart';
import '../features/market/models/product_draft.dart';
import '../features/orders/models/order_draft.dart';
import '../features/orders/screens/checkout_screen.dart';
import '../features/orders/screens/order_sent_screen.dart';
import '../features/orders/screens/my_orders_screen.dart';
import '../features/orders/screens/grower_orders_screen.dart';
import '../features/orders/screens/grower_order_screen.dart';
import '../features/stall/screens/grower_home_screen.dart';
import '../features/stall/screens/sell_screen.dart';
import '../features/stall/screens/review_screen.dart';
import '../features/stall/screens/published_screen.dart';
import '../features/stall/screens/stall_screen.dart';
import '../features/stall/screens/stock_screen.dart';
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
  final sessionRefresh = _SessionRefresh(auth.watchSession());

  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    refreshListenable: sessionRefresh,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.registerDetails,
        builder: (_, state) {
          final role = state.pathParameters['role'] == 'grower'
              ? Role.grower
              : Role.buyer;
          return RegisterDetailsScreen(role: role);
        },
      ),
      GoRoute(
        path: AppRoutes.registerPassword,
        builder: (_, state) {
          final role = state.pathParameters['role'] == 'grower'
              ? Role.grower
              : Role.buyer;
          final draft = state.extra is RegistrationDraft
              ? state.extra! as RegistrationDraft
              : RegistrationDraft(role: role, name: '', phone: '');
          return RegisterPasswordScreen(draft: draft);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            GrowerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.growerHome,
                builder: (_, _) => const GrowerHomeScreen(),
              ),
              GoRoute(
                path: AppRoutes.growerSell,
                builder: (_, state) => SellScreen(
                  initialDraft: state.extra is ProductDraft
                      ? state.extra! as ProductDraft
                      : null,
                ),
              ),
              GoRoute(
                path: AppRoutes.growerOrders,
                builder: (_, _) => const GrowerOrdersScreen(),
              ),
              GoRoute(
                path: AppRoutes.growerSellReview,
                builder: (_, state) {
                  final draft = state.extra is ProductDraft
                      ? state.extra! as ProductDraft
                      : null;
                  if (draft == null) {
                    return const PlaceholderScreen('Review and publish');
                  }
                  return ReviewScreen(draft: draft);
                },
              ),
              GoRoute(
                path: AppRoutes.growerSellPublished,
                builder: (_, state) => PublishedScreen(
                  productId: state.pathParameters['productId']!,
                ),
              ),
              GoRoute(
                path: AppRoutes.growerStall,
                builder: (_, _) => const StallScreen(),
              ),
              GoRoute(
                path: AppRoutes.growerStock,
                builder: (_, state) =>
                    StockScreen(productId: state.pathParameters['productId']!),
              ),
              GoRoute(
                path: AppRoutes.growerOrderDetail,
                builder: (_, state) => GrowerOrderScreen(
                  orderId: state.pathParameters['orderId']!,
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
                builder: (_, _) => const MarketScreen(),
              ),
              GoRoute(
                path: AppRoutes.buyerOrders,
                builder: (_, _) => const MyOrdersScreen(),
              ),
              GoRoute(
                path: AppRoutes.buyerProduct,
                builder: (_, state) => ProductScreen(
                  productId: state.pathParameters['productId']!,
                ),
              ),
              GoRoute(
                path: AppRoutes.buyerCheckout,
                builder: (_, state) {
                  final draft = state.extra is OrderDraft
                      ? state.extra! as OrderDraft
                      : null;
                  if (draft == null) {
                    return const PlaceholderScreen('Checkout');
                  }
                  return CheckoutScreen(draft: draft);
                },
              ),
              GoRoute(
                path: AppRoutes.buyerSent,
                builder: (_, state) =>
                    OrderSentScreen(orderId: state.pathParameters['orderId']!),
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
    redirect: (_, state) =>
        roleGuardLocation(sessionRefresh.session, state.uri.path),
  );
  ref.onDispose(() {
    router.dispose();
    sessionRefresh.dispose();
  });
  return router;
});

class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh(Stream<UserAccount?> sessions) {
    _subscription = sessions.listen((session) {
      _session = session;
      notifyListeners();
    });
  }

  late final StreamSubscription<UserAccount?> _subscription;
  UserAccount? _session;

  UserAccount? get session => _session;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
