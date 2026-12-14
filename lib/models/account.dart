import 'package:uuid/uuid.dart';

/// A locally stored user account (doctor or patient).
///
/// Passwords are never stored in plain text — [salt] + [passwordHash]
/// hold a SHA-256 digest computed by the authentication repository.
class Account {
  Account();

  String id = Uuid().v4();
  String name = '';
  String email = '';

  /// 'doctor' or 'patient' — matches [UserType.name].
  String role = 'patient';
  String salt = '';
  String passwordHash = '';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'salt': salt,
    'passwordHash': passwordHash,
  };

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account()
      ..id = json['id'] as String? ?? Uuid().v4()
      ..name = json['name'] as String? ?? ''
      ..email = json['email'] as String? ?? ''
      ..role = json['role'] as String? ?? 'patient'
      ..salt = json['salt'] as String? ?? ''
      ..passwordHash = json['passwordHash'] as String? ?? '';
  }
}
