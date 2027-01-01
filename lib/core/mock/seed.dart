import '../../features/auth/models/role.dart';
import '../../features/auth/models/user_account.dart';
import '../../features/market/models/product.dart';
import '../../features/orders/models/order.dart';

const demoClock = 20261112;

DateTime get seedNow => DateTime(2026, 11, 12);

List<UserAccount> seedAccounts() {
  return const [
    UserAccount(
      id: 'ahmad',
      role: Role.grower,
      name: 'Ahmad',
      phone: '0123456789',
      password: 'demo123',
      farm: 'Kolam Ahmad',
      km: 8,
    ),
    UserAccount(
      id: 'hijau',
      role: Role.grower,
      name: 'Akua Hijau',
      phone: '0110000002',
      password: 'demo123',
      farm: 'Akua Hijau Farm',
      km: 14,
    ),
    UserAccount(
      id: 'jaya',
      role: Role.grower,
      name: 'Tani Jaya',
      phone: '0110000003',
      password: 'demo123',
      farm: 'Tani Air Jaya',
      km: 22,
    ),
    UserAccount(
      id: 'siti',
      role: Role.buyer,
      name: 'Siti',
      phone: '0134567890',
      password: 'demo123',
      address: '12 Jalan Melati, Taman Seri',
    ),
    UserAccount(
      id: 'kafe',
      role: Role.buyer,
      name: 'Kafe Sudut Hijau',
      phone: '0110000005',
      password: 'demo123',
    ),
    UserAccount(
      id: 'mariam',
      role: Role.buyer,
      name: 'Puan Mariam',
      phone: '0110000006',
      password: 'demo123',
    ),
  ];
}

List<Product> seedProducts() {
  final harvested = seedNow;
  return [
    Product(
      id: 't',
      name: 'Red tilapia',
      type: ProductType.fish,
      art: 'tilapia',
      price: 14,
      unit: ProductUnit.kg,
      stock: 18,
      growerId: 'ahmad',
      harvestedOn: harvested,
    ),
    Product(
      id: 'k',
      name: 'Kangkung',
      type: ProductType.vegetable,
      art: 'kangkung',
      price: 2.5,
      unit: ProductUnit.bunch,
      stock: 30,
      growerId: 'ahmad',
      harvestedOn: harvested,
    ),
    Product(
      id: 'al',
      name: 'Lettuce',
      type: ProductType.vegetable,
      art: 'lettuce',
      price: 9,
      unit: ProductUnit.kg,
      stock: 12,
      growerId: 'ahmad',
      harvestedOn: harvested,
    ),
    Product(
      id: 'c',
      name: 'Keli (catfish)',
      type: ProductType.fish,
      art: 'catfish',
      price: 11,
      unit: ProductUnit.kg,
      stock: 20,
      growerId: 'hijau',
      harvestedOn: harvested,
    ),
    Product(
      id: 'l',
      name: 'Lettuce',
      type: ProductType.vegetable,
      art: 'lettuce',
      price: 9,
      unit: ProductUnit.kg,
      stock: 12,
      growerId: 'jaya',
      harvestedOn: harvested,
    ),
  ];
}

List<Order> seedOrders() {
  return [
    Order(
      id: 'AQP-0041',
      buyerId: 'kafe',
      productId: 't',
      qty: 5,
      unitPrice: 14,
      method: OrderMethod.delivery,
      status: OrderStatus.pending,
      scheduledAt: DateTime(2026, 11, 20, 10),
      address: 'Jalan Mawar 3, Taman Bunga',
      createdAt: seedNow,
    ),
    Order(
      id: 'AQP-0038',
      buyerId: 'mariam',
      productId: 'k',
      qty: 10,
      unitPrice: 2.5,
      method: OrderMethod.pickup,
      status: OrderStatus.accepted,
      scheduledAt: DateTime(2026, 11, 14, 9),
      address: 'Kolam Ahmad',
      createdAt: seedNow,
    ),
    Order(
      id: 'AQP-0036',
      buyerId: 'siti',
      productId: 'l',
      qty: 1,
      unitPrice: 9,
      method: OrderMethod.delivery,
      status: OrderStatus.accepted,
      scheduledAt: DateTime(2026, 11, 12, 15),
      address: '12 Jalan Melati, Taman Seri',
      createdAt: seedNow,
    ),
  ];
}
