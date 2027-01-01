enum OrderMethod { delivery, pickup }

enum OrderStatus { pending, accepted, rejected, delivered }

class Order {
  const Order({
    required this.id,
    required this.buyerId,
    required this.productId,
    required this.qty,
    required this.unitPrice,
    required this.method,
    required this.status,
    this.scheduledAt,
    required this.address,
    required this.createdAt,
  });

  final String id;
  final String buyerId;
  final String productId;
  final int qty;
  final double unitPrice;
  final OrderMethod method;
  final OrderStatus status;
  final DateTime? scheduledAt;
  final String address;
  final DateTime createdAt;

  Order copyWith({
    String? id,
    String? buyerId,
    String? productId,
    int? qty,
    double? unitPrice,
    OrderMethod? method,
    OrderStatus? status,
    DateTime? scheduledAt,
    String? address,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      buyerId: buyerId ?? this.buyerId,
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      method: method ?? this.method,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
