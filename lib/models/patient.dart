import 'package:dermatosis/models/imagery.dart';
import 'package:uuid/uuid.dart';

class Patient {
  Patient();

  String id = Uuid().v4();
  String name = '';
  String complaints = '';
  String management = '';
  String diagnosis = '';

  bool gender = false; // true -> male
  bool editing = false;
  Address? address;
  DateTime dateOfBirth = DateTime.now();
  DateTime presentation = DateTime.now();
  DateTime modifiedOn = DateTime.now();
  Contact? contact;
  List<Lesion> lesions = [];
  List<Imagery> images = [];

  String email = 'adn@gmail.com';

  Duration get age => DateTime.now().difference(dateOfBirth);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'complaints': complaints,
    'management': management,
    'diagnosis': diagnosis,
    'gender': gender,
    'editing': editing,
    'address': address?.toJson(),
    'dateOfBirth': dateOfBirth.toIso8601String(),
    'presentation': presentation.toIso8601String(),
    'modifiedOn': modifiedOn.toIso8601String(),
    'contact': contact?.toJson(),
    'lesions': lesions.map((lesion) => lesion.toJson()).toList(),
    'images': images.map((image) => image.toJson()).toList(),
    'email': email,
  };

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient()
      ..id = json['id'] as String? ?? Uuid().v4()
      ..name = json['name'] as String? ?? ''
      ..complaints = json['complaints'] as String? ?? ''
      ..management = json['management'] as String? ?? ''
      ..diagnosis = json['diagnosis'] as String? ?? ''
      ..gender = json['gender'] as bool? ?? false
      ..editing = json['editing'] as bool? ?? false
      ..address = json['address'] == null
          ? null
          : Address.fromJson(Map<String, dynamic>.from(json['address'] as Map))
      ..dateOfBirth =
          DateTime.tryParse(json['dateOfBirth'] as String? ?? '') ??
          DateTime.now()
      ..presentation =
          DateTime.tryParse(json['presentation'] as String? ?? '') ??
          DateTime.now()
      ..modifiedOn =
          DateTime.tryParse(json['modifiedOn'] as String? ?? '') ??
          DateTime.now()
      ..contact = json['contact'] == null
          ? null
          : Contact.fromJson(Map<String, dynamic>.from(json['contact'] as Map))
      ..lesions = (json['lesions'] as List? ?? const [])
          .map(
            (lesion) =>
                Lesion.fromJson(Map<String, dynamic>.from(lesion as Map)),
          )
          .toList()
      ..images = (json['images'] as List? ?? const [])
          .map(
            (image) =>
                Imagery.fromJson(Map<String, dynamic>.from(image as Map)),
          )
          .toList()
      ..email = json['email'] as String? ?? 'adn@gmail.com';
  }

  @override
  String toString() {
    return 'Patient{name: $name, gender: $gender, editing: $editing, address: $address, dateOfBirth: $dateOfBirth, contact: $contact, diagnosis: $diagnosis, lesions: $lesions, images: $images, age: $age}';
  }
}

class Lesion {
  Lesion();

  String patterns = '';

  Map<String, dynamic> toJson() => {'patterns': patterns};

  factory Lesion.fromJson(Map<String, dynamic> json) {
    return Lesion()..patterns = json['patterns'] as String? ?? '';
  }
}

class Contact {
  Contact();

  String countryCode = '';
  String mnp = '';
  String phoneCode = '';

  Map<String, dynamic> toJson() => {
    'countryCode': countryCode,
    'mnp': mnp,
    'phoneCode': phoneCode,
  };

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact()
      ..countryCode = json['countryCode'] as String? ?? ''
      ..mnp = json['mnp'] as String? ?? ''
      ..phoneCode = json['phoneCode'] as String? ?? '';
  }
}

class Address {
  Address();

  String town = '';
  String city = '';
  String province = '';
  String country = '';

  String get address => "$town, $city, $province, $country";

  Map<String, dynamic> toJson() => {
    'town': town,
    'city': city,
    'province': province,
    'country': country,
  };

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address()
      ..town = json['town'] as String? ?? ''
      ..city = json['city'] as String? ?? ''
      ..province = json['province'] as String? ?? ''
      ..country = json['country'] as String? ?? '';
  }
}
