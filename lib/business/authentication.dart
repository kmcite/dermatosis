import 'package:dermatosis/repositories/authentication_repository.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

enum UserType { doctor, patient }

final authenticationProvider = ChangeNotifierProvider<AuthenticationProvider>(create: 
  (context) => AuthenticationProvider(
    context.read<AuthenticationRepository>(),
  ),
);

class AuthenticationProvider with ChangeNotifier {
  final AuthenticationRepository authenticationRepository;
  AuthenticationProvider(this.authenticationRepository) {
    _restoreSession();
  }

  String? id;
  String name = '';
  UserType type = .doctor;
  String password = '';
  String email = '';

  /// True until the persisted session has been checked on startup.
  bool restoring = true;
  bool loading = false;
  String? error;

  Future<void> _restoreSession() async {
    try {
      final accountId = await authenticationRepository.sessionAccountId();
      if (accountId != null) {
        final account = await authenticationRepository.accountById(accountId);
        if (account != null) {
          id = account.id;
          name = account.name;
          final role = UserType.values.asNameMap()[account.role];
          if (role != null) type = role;
        } else {
          await authenticationRepository.clearSession();
        }
      }
    } finally {
      restoring = false;
      notifyListeners();
    }
  }

  void call({
    UserType? type,
    String? name,
    String? password,
    String? email,
  }) {
    this.type = type ?? this.type;
    this.name = name ?? this.name;
    this.password = password ?? this.password;
    this.email = email ?? this.email;
    notifyListeners();
  }

  bool get invalidCredentials => email == '' || password == '';
  bool get isAuthenticated => id != null;
  bool get isNotAuthenticated => !isAuthenticated;

  Future<void> login() async {
    error = null;
    loading = true;
    notifyListeners();
    try {
      final result = await authenticationRepository.login(
        type,
        email,
        password,
      );
      switch (result) {
        case Authenticated(:final id, :final name):
          this.id = id;
          this.name = name;
        case WrongUserType(:final expected, :final actual):
          error =
              'This account is registered as a ${actual.name} account, '
              'not a ${expected.name} account.';
        default:
          error = 'Invalid email or password.';
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    id = null;
    name = '';
    password = '';
    email = '';
    notifyListeners();
    await authenticationRepository.clearSession();
  }

  @override
  String toString() {
    return ''
        'id: $id, '
        'type: $type, '
        'name: $name, '
        'password: $password, '
        'email: $email, '
        'invalidCredentials: $invalidCredentials';
  }

  Future<void> register() async {
    error = null;
    loading = true;
    notifyListeners();
    try {
      final result = await authenticationRepository.register(
        type,
        name,
        email,
        password,
      );
      switch (result) {
        case Authenticated(:final id, :final name):
          this.id = id;
          this.name = name;
        case AccountAlreadyExists():
          error = 'An account with this email already exists.';
        case ValidationFailed(:final fieldErrors):
          error = fieldErrors.values.firstOrNull ?? 'Check your details.';
        default:
          error = 'Registration failed. Please try again.';
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void sendPasswordReset() {
    error = 'Password reset is not available for local accounts.';
    notifyListeners();
  }
}
