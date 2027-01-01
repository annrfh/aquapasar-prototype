import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/grower_nav_bar.dart';
import '../../../shared/widgets/product_row.dart';
import '../../market/models/product.dart';

class StallScreen extends ConsumerWidget {
  const StallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.read(mockStoreProvider);
    final grower = store.session;
    final growerId = grower?.id ?? 'ahmad';

    return StreamBuilder<List<Product>>(
      stream: ref.read(productRepositoryProvider).watchByGrower(growerId),
      builder: (context, snapshot) {
        final products = snapshot.data ?? const <Product>[];
        return AppPage(
          header: AppHeader(
            title: 'My stall',
            subtitle: grower?.farm ?? 'Your farm',
            compact: true,
          ),
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.home,
            onSelected: (tab) {
              if (tab == GrowerTab.home) {
                context.go(AppRoutes.growerHome);
              } else if (tab == GrowerTab.sell) {
                context.go(AppRoutes.growerSell);
              } else {
                context.go(AppRoutes.growerOrders);
              }
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (snapshot.connectionState == ConnectionState.waiting &&
                  snapshot.data == null)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.storefront_outlined, size: 44),
                      SizedBox(height: 8),
                      Text(
                        'Your stall is empty',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 4),
                      Text('Publish a product to get started.'),
                    ],
                  ),
                )
              else
                for (final product in products) ...[
                  ProductRow(
                    artKey: product.art,
                    isFish: product.type == ProductType.fish,
                    title: product.name,
                    subtitle:
                        'Stock: ${formatUnitQuantity(product.stock, product.unit.name)} • Tap to update',
                    trailingText:
                        '${formatMoney(product.price)} / ${product.unit.name}',
                    onTap: () => context.push(
                      AppRoutes.growerStock.replaceAll(
                        ':productId',
                        product.id,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}
