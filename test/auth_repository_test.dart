import 'package:aqua_pasar__flutter_app/core/mock/mock_api.dart';
import 'package:aqua_pasar__flutter_app/core/mock/mock_store.dart';
import 'package:aqua_pasar__flutter_app/features/auth/data/auth_repository.dart';
import 'package:aqua_pasar__flutter_app/features/auth/data/mock_auth_repository.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/registration_draft.dart';
import 'package:aqua_pasar__flutter_app/features/auth/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockStore store;
  late MockAuthRepository auth;

  setUp(() {
    store = MockStore(
      api: MockApi(readDelay: Duration.zero, writeDelay: Duration.zero),
    );
    auth = MockAuthRepository(store);
  });

  test('demo accounts can sign in and register a new account', () async {
    final ahmad = await auth.signIn('012 345 6789', 'demo123', Role.grower);
    expect(ahmad.name, 'Ahmad');
    expect(store.session?.id, 'ahmad');

    await auth.signOut();
    expect(store.session, isNull);

    final registered = await auth.register(
      const RegistrationDraft(
        role: Role.buyer,
        name: 'New Buyer',
        phone: '014 111 2222',
        address: 'Test address',
      ),
      'buyer123',
    );
    expect(registered.name, 'New Buyer');
    expect(store.session?.id, registered.id);
  });

  test('duplicate phone is rejected', () async {
    await expectLater(
      auth.register(
        const RegistrationDraft(
          role: Role.grower,
          name: 'Duplicate',
          phone: '0123456789',
        ),
        'secret1',
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          AuthErrorCode.duplicatePhone,
        ),
      ),
    );
  });

  test('wrong password and wrong role are rejected', () async {
    await expectLater(
      auth.signIn('0123456789', 'wrong123', Role.grower),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          AuthErrorCode.invalidCredentials,
        ),
      ),
    );
    await expectLater(
      auth.signIn('0123456789', 'demo123', Role.buyer),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          AuthErrorCode.wrongRole,
        ),
      ),
    );
  });

  test('sign out clears the session and code validation uses 4821', () async {
    await auth.signIn('0134567890', 'demo123', Role.buyer);
    expect(store.session?.name, 'Siti');

    await auth.signOut();
    expect(store.session, isNull);

    await auth.requestCode('0134567890');
    expect(auth.isCodeValid('4821'), isTrue);
    expect(auth.isCodeValid('1234'), isFalse);
  });

  test('failed auth write changes no session or account state', () async {
    store.api.failNext('auth.signIn');
    await expectLater(
      auth.signIn('0123456789', 'demo123', Role.grower),
      throwsA(isA<Exception>()),
    );
    expect(store.session, isNull);
    expect(store.accounts.length, 6);
  });
}
