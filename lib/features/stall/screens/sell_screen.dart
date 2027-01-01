import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/choice_chip_row.dart';
import '../../../shared/widgets/grower_nav_bar.dart';
import '../../../shared/widgets/quantity_stepper.dart';
import '../../market/models/product_draft.dart';
import '../controllers/sell_controller.dart';

class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({this.initialDraft, super.key});

  final ProductDraft? initialDraft;

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> {
  SellController? _controller;
  late final TextEditingController _priceController;
  bool _photoMessageVisible = false;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.read(mockStoreProvider);
    final growerId = store.session?.id ?? 'ahmad';
    if (_controller == null) {
      _controller = SellController(
        growerId: growerId,
        initialDraft: widget.initialDraft,
      );
      _priceController.text = _controller!.priceText;
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final controller = _controller!;
        if (_priceController.text != controller.priceText &&
            !controller.priceManuallyEdited) {
          _priceController.text = controller.priceText;
        }

        return AppPage(
          header: AppHeader(
            title: 'Sell produce',
            subtitle: store.session?.farm ?? 'Your farm',
            onBack: () => context.go(AppRoutes.growerHome),
            compact: true,
          ),
          bottomNavigationBar: GrowerNavBar(
            currentTab: GrowerTab.sell,
            onSelected: (tab) {
              if (tab == GrowerTab.home) {
                context.go(AppRoutes.growerHome);
              } else if (tab == GrowerTab.orders) {
                context.go(AppRoutes.growerOrders);
              }
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceChipRow<SellCategory>(
                options: const [
                  ChoiceChipOption(value: SellCategory.fish, label: 'Fish'),
                  ChoiceChipOption(
                    value: SellCategory.vegetables,
                    label: 'Vegetables',
                  ),
                ],
                selectedValue: controller.category,
                onSelected: (category) {
                  controller.setCategory(category);
                  _priceController.text = controller.priceText;
                },
              ),
              const SizedBox(height: 16),
              Text('Produce', style: AppText.cardTitle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in controller.options)
                    ChoiceChip(
                      label: Text(
                        '${option.name} ${formatMoney(option.price)}',
                        style: AppText.bodyBold,
                      ),
                      selected: controller.selectedName == option.name,
                      onSelected: (_) {
                        controller.setSelectedName(option.name);
                        _priceController.text = controller.priceText;
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Price',
                hintText: 'Price',
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: controller.priceError,
                prefixIcon: const Icon(Icons.payments_outlined),
                onChanged: controller.setPriceText,
              ),
              const SizedBox(height: 12),
              QuantityStepper(
                value: controller.quantity,
                displayValue: formatUnitQuantity(
                  controller.quantity,
                  controller.selectedOption.unit.name,
                ),
                min: 1,
                onChanged: controller.setQuantity,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Add photo',
                variant: AppButtonVariant.white,
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.tealEnd,
                ),
                onPressed: () {
                  setState(() => _photoMessageVisible = true);
                },
              ),
              if (_photoMessageVisible) ...[
                const SizedBox(height: 8),
                const Text(
                  'Photo upload is coming later.',
                  textAlign: TextAlign.center,
                  style: AppText.body,
                ),
              ],
              const SizedBox(height: 16),
              AppButton(
                label: 'Review',
                onPressed: controller.canContinue
                    ? () {
                        if (!controller.isPriceValid) {
                          controller.validatePrice();
                          return;
                        }
                        final draft = controller.buildDraft(
                          harvestedOn: DateTime.now(),
                        );
                        context.push(AppRoutes.growerSellReview, extra: draft);
                      }
                    : () => controller.validatePrice(),
              ),
            ],
          ),
        );
      },
    );
  }
}
