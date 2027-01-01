import '../models/registration_draft.dart';
import '../models/role.dart';
import '../models/user_account.dart';

enum AuthErrorCode { duplicatePhone, invalidCredentials, wrongRole }

class AuthException implements Exception {
  const AuthException(this.code, [this.message = 'Authentication failed']);

  final AuthErrorCode code;
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

abstract class AuthRepository {
  Stream<UserAccount?> watchSession();
  Future<void> requestCode(String phone);
  bool isCodeValid(String code);
  Future<UserAccount> register(RegistrationDraft draft, String password);
  Future<UserAccount> signIn(String phone, String password, Role role);
  Future<void> signOut();
}
