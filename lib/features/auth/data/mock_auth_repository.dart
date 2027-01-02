import '../../../core/mock/mock_store.dart';
import '../models/registration_draft.dart';
import '../models/role.dart';
import '../models/user_account.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this.store);

  final MockStore store;
  String? _codePhone;

  @override
  Stream<UserAccount?> watchSession() => store.watchSession();

  @override
  Future<void> requestCode(String phone) async {
    await store.api.read<void>('auth.requestCode', () {
      _codePhone = phone;
    });
  }

  @override
  bool isCodeValid(String code) => code == '4821';

  @override
  Future<UserAccount> register(RegistrationDraft draft, String password) async {
    if (password.length < 6) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Use at least 6 characters.',
      );
    }

    final phone = draft.phone.replaceAll(RegExp(r'\D'), '');
    for (final account in store.accounts) {
      if (account.phone.replaceAll(RegExp(r'\D'), '') == phone) {
        throw const AuthException(
          AuthErrorCode.duplicatePhone,
          'This phone number is already registered.',
        );
      }
    }

    return store.api.write('auth.register', () async {
      final normalizedPhone = phone;
      final id = '${draft.role.name}_${DateTime.now().microsecondsSinceEpoch}';
      final account = UserAccount(
        id: id,
        role: draft.role,
        name: draft.name,
        phone: normalizedPhone,
        password: password,
        farm: draft.farm,
        km: draft.km,
        address: draft.address,
      );
      store.commitAccounts([...store.accounts, account]);
      await store.persistSession(account);
      return account;
    });
  }

  @override
  Future<UserAccount> signIn(String phone, String password, Role role) async {
    return store.api.write('auth.signIn', () async {
      final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '');
      UserAccount? account;
      for (final candidate in store.accounts) {
        if (candidate.phone.replaceAll(RegExp(r'\D'), '') == normalizedPhone) {
          account = candidate;
          break;
        }
      }
      if (account == null) {
        throw const AuthException(
          AuthErrorCode.invalidCredentials,
          'Phone number or password is incorrect.',
        );
      }
      if (account.role != role) {
        throw const AuthException(
          AuthErrorCode.wrongRole,
          'This account belongs to a different role.',
        );
      }
      if (account.password != password) {
        throw const AuthException(
          AuthErrorCode.invalidCredentials,
          'Phone number or password is incorrect.',
        );
      }
      await store.persistSession(account);
      return account;
    });
  }

  @override
  Future<void> signOut() async {
    await store.api.write('auth.signOut', () async {
      await store.persistSession(null);
    });
  }

  String? get codePhone => _codePhone;
}
