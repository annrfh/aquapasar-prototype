import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/mock/mock_store.dart';
import '../../auth/models/user_account.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/buyer_nav_bar.dart';
import '../../../shared/widgets/choice_chip_row.dart';
import '../../../shared/widgets/product_row.dart';
import '../../../shared/widgets/status_chip.dart';
import '../controllers/market_controller.dart';
import '../models/product.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  MarketController? _controller;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller ??= MarketController(ref.read(productRepositoryProvider));
    final controller = _controller!;
    final store = ref.read(mockStoreProvider);
    final buyer = store.session;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final products = controller.products;
        return AppPage(
          header: AppHeader(
            title: 'Fresh today, ${buyer?.name ?? 'Siti'}',
            compact: true,
          ),
          bottomNavigationBar: BuyerNavBar(
            currentTab: BuyerTab.market,
            onSelected: (tab) {
              if (tab == BuyerTab.orders) {
                context.go(AppRoutes.buyerOrders);
              }
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                hintText: 'Search produce',
                prefixIcon: const Icon(Icons.search),
                controller: _searchController,
                onChanged: controller.setSearch,
              ),
              const SizedBox(height: 12),
              ChoiceChipRow<MarketFilter>(
                options: const [
                  ChoiceChipOption(value: MarketFilter.all, label: 'All'),
                  ChoiceChipOption(value: MarketFilter.fish, label: 'Fish'),
                  ChoiceChipOption(
                    value: MarketFilter.vegetables,
                    label: 'Vegetables',
                  ),
                ],
                selectedValue: controller.filter,
                onSelected: controller.setFilter,
              ),
              const SizedBox(height: 16),
              if (products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48),
                      SizedBox(height: 8),
                      Text(
                        'No fresh produce found',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                for (final product in products) ...[
                  _MarketProductRow(
                    product: product,
                    store: store,
                    onTap: product.stock > 0
                        ? () => context.go(
                            AppRoutes.buyerProduct.replaceAll(
                              ':productId',
                              product.id,
                            ),
                          )
                        : null,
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

class _MarketProductRow extends StatelessWidget {
  const _MarketProductRow({
    required this.product,
    required this.store,
    required this.onTap,
  });

  final Product product;
  final MockStore store;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    UserAccount? grower;
    for (final account in store.accounts) {
      if (account.id == product.growerId) {
        grower = account;
        break;
      }
    }
    final subtitle = '${grower?.farm ?? 'Local farm'} • ${grower?.km ?? 0} km';
    final soldOut = product.stock <= 0;

    return ProductRow(
      artKey: product.art,
      isFish: product.type.name == 'fish',
      title: product.name,
      subtitle: subtitle,
      trailingText: '${formatMoney(product.price)} / ${product.unit.name}',
      badge: soldOut
          ? const StatusChip(label: 'Sold out', tone: StatusChipTone.error)
          : null,
      dimmed: soldOut,
      onTap: onTap,
    );
  }
}
