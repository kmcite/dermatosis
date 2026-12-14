import 'dart:async';

import 'package:dermatosis/models/account.dart';
import 'package:dermatosis/models/doctor.dart';
import 'package:dermatosis/models/imagery.dart';
import 'package:dermatosis/models/patient.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_database/shared_database.dart';

final storeServiceProvider = Provider<StoreService>(
  create: (_) => StoreService(),
);

/// Persistence backed by on-device static [SharedDatabase].
class StoreService {
  static const _collections = [
    'patients',
    'doctors',
    'imageries',
    'accounts',
    'session',
  ];

  final Map<String, List<SharedRecord>> _records = {};
  final Map<String, List<StreamController<List<SharedRecord>>>> _watchers = {};

  Future<void> init() async {
    await SharedDatabase.open();
    for (final name in _collections) {
      await SharedDatabase.ensureCollection(name);
      final rows = await SharedDatabase.getAll(name);
      _records[name] = rows;
      SharedDatabase.watchCollection(name).listen((records) {
        _records[name] = records;
        _emit(name);
      });
    }
  }

  Future<void> put<T>(T item) async {
    final name = _collectionName<T>();
    final data = _toJson(item);
    final id = data['id'] as String;
    _upsert(name, SharedRecord(id: id, data: data));
    try {
      await SharedDatabase.put(name, data, id: id);
    } catch (error, stackTrace) {
      debugPrint('StoreService: failed to persist $name record $id: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> remove<T>(String id) async {
    final name = _collectionName<T>();
    _records[name]?.removeWhere((record) => record.id == id);
    _emit(name);
    try {
      await SharedDatabase.removeById(name, id);
    } catch (error, stackTrace) {
      debugPrint('StoreService: failed to delete $name record $id: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> removeAll<T>() async {
    final name = _collectionName<T>();
    _records[name] = [];
    _emit(name);
    try {
      await SharedDatabase.removeAll(name);
    } catch (error, stackTrace) {
      debugPrint('StoreService: failed to clear $name: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  List<T> getAll<T>() {
    return (_records[_collectionName<T>()] ?? const [])
        .map(_fromJson<T>)
        .toList();
  }

  Stream<List<T>> watch<T>() {
    final name = _collectionName<T>();
    final controller = StreamController<List<SharedRecord>>.broadcast();
    (_watchers[name] ??= []).add(controller);
    controller.add(_records[name] ?? const []);
    return controller.stream.map(
      (records) => records.map(_fromJson<T>).toList(),
    );
  }

  void _upsert(String name, SharedRecord record) {
    final records = List<SharedRecord>.of(_records[name] ?? const []);
    final index = records.indexWhere((r) => r.id == record.id);
    if (index >= 0) {
      records[index] = record;
    } else {
      records.add(record);
    }
    _records[name] = records;
    _emit(name);
  }

  void _emit(String name) {
    final records = _records[name] ?? const [];
    for (final controller in _watchers[name] ?? const []) {
      controller.add(records);
    }
  }

  String _collectionName<T>() {
    if (T == Patient) return 'patients';
    if (T == Doctor) return 'doctors';
    if (T == Imagery) return 'imageries';
    if (T == Account) return 'accounts';
    throw ArgumentError('No shared_database collection for type $T');
  }

  Map<String, dynamic> _toJson<T>(T item) {
    if (item is Patient) return item.toJson();
    if (item is Doctor) return item.toJson();
    if (item is Imagery) return item.toJson();
    if (item is Account) return item.toJson();
    throw ArgumentError('Cannot serialize type ${item.runtimeType}');
  }

  T _fromJson<T>(SharedRecord record) {
    final data = record.data;
    if (T == Patient) return Patient.fromJson(data) as T;
    if (T == Doctor) return Doctor.fromJson(data) as T;
    if (T == Imagery) return Imagery.fromJson(data) as T;
    if (T == Account) return Account.fromJson(data) as T;
    throw ArgumentError('Cannot deserialize type $T');
  }
}