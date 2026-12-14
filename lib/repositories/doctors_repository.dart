import 'package:dermatosis/models/doctor.dart';
import 'package:dermatosis/services/store.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:provider/provider.dart';

final doctorsRepositoryProvider = Provider<DoctorsRepository>(create: 
  (context) => DoctorsRepository(context.read<StoreService>()),
);

class DoctorsRepository {
  final StoreService storeService;
  DoctorsRepository(this.storeService);
  Doctor? search(String email) {
    return getAll().where((doctor) => doctor.email == email).firstOrNull;
  }

  List<Doctor> getAll() => storeService.getAll<Doctor>();
  Stream<List<Doctor>> watch() => storeService.watch<Doctor>();
}
