import 'package:uuid/uuid.dart';

class Doctor {
  Doctor();

  String id = Uuid().v4();
  String name = '';
  String description = '';
  String email = 'adn@gmail.com';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'email': email,
  };

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor()
      ..id = json['id'] as String? ?? Uuid().v4()
      ..name = json['name'] as String? ?? ''
      ..description = json['description'] as String? ?? ''
      ..email = json['email'] as String? ?? 'adn@gmail.com';
  }
}
