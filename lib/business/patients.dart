import 'package:dermatosis/models/patient.dart';
import 'package:dermatosis/repositories/patients_repository.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

final patientsProvider = ChangeNotifierProvider<PatientsProvider>(create: 
  (context) => PatientsProvider(context.read<PatientsRepository>()),
);

class PatientsProvider with ChangeNotifier {
  final PatientsRepository patientsRepository;
  PatientsProvider(this.patientsRepository) {
    refresh();
  }

  var patients = <Patient>[];

  void refresh() {
    patients = patientsRepository.getAll()
      ..sort((a, b) => b.modifiedOn.compareTo(a.modifiedOn));
    notifyListeners();
  }

  Future<void> put(Patient patient) async {
    // this modifiedOn is used in recently modified feature
    patient.modifiedOn = DateTime.now();
    await patientsRepository.put(patient);
    refresh();
  }

  Future<void> remove(String id) async {
    await patientsRepository.remove(id);
    refresh();
  }

  Future<void> removeAll() async {
    await patientsRepository.removeAll();
    refresh();
  }

  Patient? get(String id) =>
      patients.where((patient) => patient.id == id).firstOrNull;
}
