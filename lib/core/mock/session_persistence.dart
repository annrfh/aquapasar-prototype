import 'package:shared_preferences/shared_preferences.dart';

abstract interface class SessionPersistence {
  Future<String?> readAccountId();
  Future<void> writeAccountId(String? accountId);
}

class MemorySessionPersistence implements SessionPersistence {
  String? _accountId;

  @override
  Future<String?> readAccountId() async => _accountId;

  @override
  Future<void> writeAccountId(String? accountId) async {
    _accountId = accountId;
  }
}

class PreferencesSessionPersistence implements SessionPersistence {
  PreferencesSessionPersistence({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _accountIdKey = 'mock_session_account_id';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> readAccountId() => _preferences.getString(_accountIdKey);

  @override
  Future<void> writeAccountId(String? accountId) async {
    if (accountId == null) {
      await _preferences.remove(_accountIdKey);
    } else {
      await _preferences.setString(_accountIdKey, accountId);
    }
  }
}
