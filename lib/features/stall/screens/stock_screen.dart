import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/format/formatters.dart';
import '../../../core/mock/mock_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/choice_chip_row.dart';
import '../../../shared/widgets/product_art.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../market/models/product.dart';
import '../controllers/stock_controller.dart';

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  StockController? _controller;
  bool _allowPop = false;
  bool _discardDialogOpen = false;
  String? _errorText;

  @override
  void didUpdateWidget(covariant StockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      _controller?.dispose();
      _controller = null;
      _allowPop = false;
      _errorText = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final controller = _controller;
    if (controller == null || controller.isSaving) return;
    setState(() => _errorText = null);
    try {
      await controller.save();
      if (!mounted) return;
      _allowPop = true;
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) context.pop();
    } on MockApiException {
      if (!mounted) return;
      setState(() {
        _errorText = 'Could not save stock. Please try again.';
      });
    } on StateError {
      if (!mounted) return;
      setState(() {
        _errorText = 'This product is no longer available.';
      });
    }
  }

  Future<void> _handleBack() async {
    final controller = _controller;
    if (controller == null || !controller.hasUnsavedChanges) {
      if (mounted) context.pop();
      return;
    }
    await _confirmDiscard();
  }

  Future<void> _confirmDiscard() async {
    if (_discardDialogOpen || !mounted) return;
    _discardDialogOpen = true;
    try {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your stock changes have not been saved.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Discard changes'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
      _controller?.discardChanges();
      _allowPop = true;
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) context.pop();
    } finally {
      _discardDialogOpen = false;
    }
  }

  void _onPopInvoked(bool didPop) {
    if (!didPop && _controller?.hasUnsavedChanges == true) {
      unawaited(_confirmDiscard());
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.read(productRepositoryProvider);
    return StreamBuilder<Product?>(
      stream: repository.watch(widget.productId),
      builder: (context, snapshot) {
        final product = snapshot.data;
        if (product != null && _controller == null) {
          _controller = StockController(
            repository: repository,
            product: product,
          );
        }

        final controller = _controller;
        Widget buildPage() => AppPage(
          header: AppHeader(
            title: 'Update stock',
            subtitle: product?.name,
            onBack: _handleBack,
            compact: true,
          ),
          body: product == null
              ? _loadingOrUnavailable(snapshot)
              : controller == null
              ? const Center(child: CircularProgressIndicator())
              : _stockBody(context, product, controller),
        );

        if (controller == null) {
          return PopScope<Object?>(
            canPop: true,
            onPopInvokedWithResult: (didPop, _) => _onPopInvoked(didPop),
            child: buildPage(),
          );
        }

        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) => PopScope<Object?>(
            canPop: _allowPop || !controller.hasUnsavedChanges,
            onPopInvokedWithResult: (didPop, _) => _onPopInvoked(didPop),
            child: buildPage(),
          ),
        );
      },
    );
  }

  Widget _loadingOrUnavailable(AsyncSnapshot<Product?> snapshot) {
    if (snapshot.hasError) {
      return const Center(child: Text('Could not load this product.'));
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    return const Center(child: Text('This product is no longer available.'));
  }

  Widget _stockBody(
    BuildContext context,
    Product product,
    StockController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 150,
            child: ProductArt(
              artKey: product.art,
              isFish: product.type == ProductType.fish,
              fit: BoxFit.contain,
              semanticLabel: product.name,
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Now on your stall'),
              const SizedBox(height: 4),
              Text(
                formatUnitQuantity(product.stock, product.unit.name),
                style: AppText.displayValue,
              ),
              Text(
                '${formatMoney(product.price)} / ${product.unit.name}',
                style: AppText.body,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('How much do you have now?', style: AppText.cardTitle),
        const SizedBox(height: 8),
        QuantityStepper(
          value: controller.stock,
          displayValue: formatUnitQuantity(controller.stock, product.unit.name),
          min: 0,
          onChanged: controller.setStock,
        ),
        const SizedBox(height: 14),
        Text('Harvest date', style: AppText.cardTitle),
        const SizedBox(height: 8),
        ChoiceChipRow<HarvestDateOption?>(
          options: const [
            ChoiceChipOption(value: HarvestDateOption.today, label: 'Today'),
            ChoiceChipOption(
              value: HarvestDateOption.yesterday,
              label: 'Yesterday',
            ),
            ChoiceChipOption(
              value: HarvestDateOption.twoDaysAgo,
              label: '2 days ago',
            ),
          ],
          selectedValue: controller.selectedHarvestDate,
          onSelected: (option) {
            if (option != null) controller.selectHarvestDate(option);
          },
        ),
        const SizedBox(height: 16),
        if (controller.showSoldOutMessage) ...[
          Text(
            'Marked as sold out. Use + Add to restock.',
            textAlign: TextAlign.center,
            style: AppText.bodyBold.copyWith(color: AppColors.tealEnd),
          ),
          const SizedBox(height: 12),
        ],
        if (_errorText != null) ...[
          Text(
            _errorText!,
            textAlign: TextAlign.center,
            style: AppText.bodyBold.copyWith(color: AppColors.errorText),
          ),
          const SizedBox(height: 12),
        ],
        AppButton(
          label: 'Save',
          loading: controller.isSaving,
          onPressed: controller.isSaving ? null : _save,
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Mark as sold out',
          variant: AppButtonVariant.dangerText,
          onPressed: controller.isSaving ? null : controller.markSoldOut,
        ),
      ],
    );
  }
}
