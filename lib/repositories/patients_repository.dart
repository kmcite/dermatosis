import 'package:dermatosis/models/patient.dart';
import 'package:dermatosis/services/store.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:provider/provider.dart';

final patientsRepositoryProvider = Provider<PatientsRepository>(create: 
  (context) => PatientsRepository(context.read<StoreService>()),
);

class PatientsRepository {
  PatientsRepository(this.storeService);
  StoreService storeService;
  Patient? search(String email) {
    return getAll().where((patient) => patient.email == email).firstOrNull;
  }

  List<Patient> getAll() {
    return storeService.getAll<Patient>();
  }

  Future<void> put(Patient patient) {
    return storeService.put(patient);
  }

  Future<void> remove(String id) {
    return storeService.remove<Patient>(id);
  }

  Future<void> removeAll() {
    return storeService.removeAll<Patient>();
  }
}
