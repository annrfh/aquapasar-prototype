import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../features/auth/widgets/sign_out_dialog.dart';
import 'providers.dart';
import 'routes.dart';

class GrowerShell extends ConsumerWidget {
  const GrowerShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // Let nested route pages own their keyboard resize policy.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.tealHeaderGradient),
        ),
        title: const Text('Grower'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _confirmSignOut(context, ref, navigationShell),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: navigationShell,
    );
  }
}

class BuyerShell extends ConsumerWidget {
  const BuyerShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // Let nested route pages own their keyboard resize policy.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.tealHeaderGradient),
        ),
        title: const Text('Buyer'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _confirmSignOut(context, ref, navigationShell),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: navigationShell,
    );
  }
}

Future<void> _confirmSignOut(
  BuildContext context,
  WidgetRef ref,
  StatefulNavigationShell navigationShell,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const SignOutDialog(),
  );
  if (confirmed != true || !context.mounted) return;

  navigationShell.goBranch(0, initialLocation: true);
  await ref.read(authRepositoryProvider).signOut();
  if (!context.mounted) return;
  context.go(AppRoutes.welcome);
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: null,
      body: Center(child: Text('Page not found')),
    );
  }
}
