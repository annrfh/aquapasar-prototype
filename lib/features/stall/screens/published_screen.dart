import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/product_art.dart';
import '../../market/models/product.dart';

class PublishedScreen extends ConsumerWidget {
  const PublishedScreen({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Product?>(
      stream: ref.read(productRepositoryProvider).watch(productId),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            product == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (product == null) {
          return AppPage(
            header: AppHeader(
              title: 'Product unavailable',
              onBack: () => context.go(AppRoutes.growerHome),
            ),
            body: const Center(child: Text('This product could not be found.')),
          );
        }

        return AppPage(
          header: AppHeader(
            title: 'Product published',
            subtitle: 'Your stall is updated',
            onBack: () => context.go(AppRoutes.growerHome),
            compact: true,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: ProductArt(
                        artKey: product.art,
                        isFish: product.type == ProductType.fish,
                        fit: BoxFit.contain,
                        semanticLabel: product.name,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(product.name, style: AppText.cardTitle),
                    const SizedBox(height: 4),
                    Text(
                      '${formatMoney(product.price)} / ${product.unit.name}',
                      style: AppText.bodyBold,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatUnitQuantity(product.stock, product.unit.name),
                      style: AppText.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Back to Home',
                onPressed: () => context.go(AppRoutes.growerHome),
              ),
            ],
          ),
        );
      },
    );
  }
}
