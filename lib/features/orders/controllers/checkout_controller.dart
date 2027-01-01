import '../../orders/models/order_draft.dart';

class CheckoutController {
  const CheckoutController(this.draft);

  final OrderDraft draft;

  double get itemTotal => draft.qty * draft.unitPrice;
  double get deliveryFee => 0;
  double get total => itemTotal + deliveryFee;
}
