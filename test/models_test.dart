import 'package:aqua_pasar__flutter_app/core/format/formatters.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/registration_draft.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/user_account.dart';
import 'package:aqua_pasar__flutter_app/features/market/models/product.dart';
import 'package:aqua_pasar__flutter_app/features/orders/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('immutable model copyWith updates selected values', () {
    const account = UserAccount(
      id: 'ahmad',
      role: Role.grower,
      name: 'Ahmad',
      phone: '012345678',
      password: 'secret',
      farm: 'Kolam Ahmad',
      km: 8,
    );
    final changed = account.copyWith(name: 'Ahmad Ali');

    expect(changed.name, 'Ahmad Ali');
    expect(changed.farm, 'Kolam Ahmad');

    const draft = RegistrationDraft(
      role: Role.buyer,
      name: 'Siti',
      phone: '019876543',
    );
    expect(draft.copyWith(phone: '018765432').phone, '018765432');

    final product = Product(
      id: 't',
      name: 'Red tilapia',
      type: ProductType.fish,
      art: 'tilapia',
      price: 14,
      unit: ProductUnit.kg,
      stock: 18,
      growerId: 'ahmad',
      harvestedOn: DateTime(2026, 12, 31),
    );
    expect(product.copyWith(stock: 17).stock, 17);

    final order = Order(
      id: 'AQP-0041',
      buyerId: 'kafe',
      productId: 't',
      qty: 5,
      unitPrice: 14,
      method: OrderMethod.delivery,
      status: OrderStatus.pending,
      address: 'Jalan Mawar',
      createdAt: DateTime(2026, 12, 31),
    );
    expect(
      order.copyWith(status: OrderStatus.accepted).status,
      OrderStatus.accepted,
    );
  });

  test('formatters format money, plural units, and harvest dates', () {
    expect(formatMoney(28), 'RM 28.00');
    expect(formatMoney(2.5), 'RM 2.50');
    expect(formatUnitQuantity(1, 'bunch'), '1 bunch');
    expect(formatUnitQuantity(10, 'bunch'), '10 bunches');
    expect(formatUnitQuantity(18, 'kg'), '18 kg');
    expect(formatHarvestedDate(DateTime(2020, 1, 1)), '1 Jan 2020');
    expect(
      formatScheduledDate(DateTime(2027, 1, 1, 0, 5)),
      'Fri 1 Jan, 12:05 AM',
    );
  });
}
