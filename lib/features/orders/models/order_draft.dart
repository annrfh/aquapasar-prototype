import 'order.dart';

class OrderDraft {
  const OrderDraft({
    required this.buyerId,
    required this.productId,
    required this.qty,
    required this.unitPrice,
    required this.method,
    this.scheduledAt,
    required this.address,
  });

  final String buyerId;
  final String productId;
  final int qty;
  final double unitPrice;
  final OrderMethod method;
  final DateTime? scheduledAt;
  final String address;

  OrderDraft copyWith({
    String? buyerId,
    String? productId,
    int? qty,
    double? unitPrice,
    OrderMethod? method,
    DateTime? scheduledAt,
    String? address,
  }) {
    return OrderDraft(
      buyerId: buyerId ?? this.buyerId,
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      method: method ?? this.method,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address ?? this.address,
    );
  }
}
