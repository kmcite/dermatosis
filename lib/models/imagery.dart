import 'dart:io';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

class Imagery {
  Imagery();

  String id = Uuid().v4();
  String path = '';

  Uint8List? get image {
    try {
      return File(path).readAsBytesSync();
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {'id': id, 'path': path};

  factory Imagery.fromJson(Map<String, dynamic> json) {
    return Imagery()
      ..id = json['id'] as String? ?? Uuid().v4()
      ..path = json['path'] as String? ?? '';
  }
}
