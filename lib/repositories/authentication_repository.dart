import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dermatosis/business/authentication.dart';
import 'package:dermatosis/models/account.dart';
import 'package:dermatosis/services/store.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:provider/provider.dart';
import 'package:shared_database/shared_database.dart';
import 'package:uuid/uuid.dart';

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(create: 
  (context) =>
      AuthenticationRepository(context.read<StoreService>()),
);

/// Local account authentication backed by the shared database.
///
/// Accounts live in the `accounts` collection; passwords are stored as a
/// SHA-256 hash salted with a per-account random salt. The signed-in
/// account id is persisted in the `session` collection so logins survive
/// restarts.
class AuthenticationRepository {
  final StoreService storeService;
  AuthenticationRepository(this.storeService);

  Future<AuthenticationResult> login(
    UserType type,
    String email,
    String password,
  ) async {
    final account = _findByEmail(email);
    if (account == null || !_verifyPassword(account, password)) {
      return const InvalidCredentials();
    }

    final actualRole =
        UserType.values.asNameMap()[account.role] ?? UserType.patient;
    if (actualRole != type) {
      return WrongUserType(type, actualRole);
    }

    await _saveSession(account.id);
    return Authenticated(account.id, account.name);
  }

  Future<AuthenticationResult> register(
    UserType type,
    String name,
    String email,
    String password,
  ) async {
    final fieldErrors = <String, String>{};
    final trimmedEmail = email.trim();
    if (!trimmedEmail.contains('@')) {
      fieldErrors['email'] = 'Enter a valid email address.';
    }
    if (password.length < 8) {
      fieldErrors['password'] = 'Password must be at least 8 characters.';
    }
    if (fieldErrors.isNotEmpty) {
      return ValidationFailed(fieldErrors);
    }

    if (_findByEmail(trimmedEmail) != null) {
      return const AccountAlreadyExists();
    }

    final salt = Uuid().v4();
    final account = Account()
      ..name = name.trim()
      ..email = trimmedEmail
      ..role = type.name
      ..salt = salt
      ..passwordHash = _hash(salt, password);
    await storeService.put(account);

    return login(type, trimmedEmail, password);
  }

  Future<Account?> accountById(String id) async {
    return storeService.getAll<Account>().where((a) => a.id == id).firstOrNull;
  }

  /// The account id stored by the last successful login, if any.
  Future<String?> sessionAccountId() async {
    try {
      final record = await SharedDatabase.getById('session', 'current');
      return record?.data['accountId'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      await SharedDatabase.removeById('session', 'current');
    } catch (_) {}
  }

  Account? _findByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return storeService
        .getAll<Account>()
        .where((a) => a.email.toLowerCase() == normalized)
        .firstOrNull;
  }

  bool _verifyPassword(Account account, String password) {
    return _hash(account.salt, password) == account.passwordHash;
  }

  String _hash(String salt, String password) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  Future<void> _saveSession(String accountId) async {
    try {
      await SharedDatabase.put(
        'session',
        {'accountId': accountId},
        id: 'current',
      );
    } catch (_) {}
  }
}

sealed class AuthenticationResult {
  const AuthenticationResult();
}

class Authenticated extends AuthenticationResult {
  final String id;
  final String name;
  const Authenticated(this.id, this.name);
}

/// Email/password didn't match an account — most common case, safe to show directly.
class InvalidCredentials extends AuthenticationResult {
  const InvalidCredentials();
}

/// Login succeeded but the account's role doesn't match the login screen used.
class WrongUserType extends AuthenticationResult {
  final UserType expected;
  final UserType actual;
  const WrongUserType(this.expected, this.actual);
}

/// Registration: email already registered.
class AccountAlreadyExists extends AuthenticationResult {
  const AccountAlreadyExists();
}

/// Registration: field validation failed (weak password, bad email format, etc).
class ValidationFailed extends AuthenticationResult {
  final Map<String, String> fieldErrors; // field name -> message
  const ValidationFailed(this.fieldErrors);
}
