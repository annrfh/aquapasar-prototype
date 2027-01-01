import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/mock/mock_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/product_art.dart';
import '../../market/models/product.dart';
import '../../market/models/product_draft.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.draft, super.key});

  final ProductDraft draft;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _publishing = false;
  bool _publishLock = false;
  String? _errorText;

  Future<void> _publish() async {
    if (_publishLock) return;
    _publishLock = true;
    setState(() {
      _publishing = true;
      _errorText = null;
    });

    try {
      final product = await ref
          .read(productRepositoryProvider)
          .publish(widget.draft);
      if (!mounted) return;
      context.go(
        AppRoutes.growerSellPublished.replaceAll(':productId', product.id),
      );
    } on MockApiException {
      if (!mounted) return;
      setState(() {
        _errorText = 'Could not publish the product. Please try again.';
      });
    } finally {
      _publishLock = false;
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return AppPage(
      header: AppHeader(
        title: 'Review product',
        onBack: () => context.pop(),
        compact: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 180,
                  child: ProductArt(
                    artKey: draft.art,
                    isFish: draft.type == ProductType.fish,
                    fit: BoxFit.contain,
                    semanticLabel: draft.name,
                  ),
                ),
                const SizedBox(height: 12),
                Text(draft.name, style: AppText.cardTitle),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                _ReviewRow(
                  label: 'Price',
                  value: '${formatMoney(draft.price)} / ${draft.unit.name}',
                ),
                const Divider(height: 24),
                _ReviewRow(
                  label: 'Quantity',
                  value: formatUnitQuantity(draft.stock, draft.unit.name),
                ),
                const Divider(height: 24),
                _ReviewRow(
                  label: 'Harvested',
                  value: formatHarvestedDate(draft.harvestedOn),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_errorText != null) ...[
            Text(
              _errorText!,
              textAlign: TextAlign.center,
              style: AppText.bodyBold.copyWith(color: AppColors.errorText),
            ),
            const SizedBox(height: 12),
          ],
          AppButton(
            label: '✓ Publish',
            loading: _publishing,
            onPressed: _publishing ? null : _publish,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Change something',
            variant: AppButtonVariant.white,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        Text(value, style: AppText.bodyBold),
      ],
    );
  }
}
