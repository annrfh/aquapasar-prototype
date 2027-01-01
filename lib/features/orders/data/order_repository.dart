import '../models/order.dart';
import '../models/order_draft.dart';

abstract class OrderRepository {
  Stream<List<Order>> watchForBuyer(String buyerId);
  Stream<List<Order>> watchForGrower(String growerId);
  Stream<Order?> watch(String id);
  Future<Order> place(OrderDraft draft);
  Future<void> accept(String id);
  Future<void> reject(String id);
}
