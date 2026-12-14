import 'package:dermatosis/models/doctor.dart';
import 'package:dermatosis/repositories/doctors_repository.dart';
import 'package:dermatosis/utils/extensions.dart';
import 'package:provider/provider.dart';

final doctorsProvider = Provider<DoctorsBloc>(create: 
  (context) => DoctorsBloc(context.read<DoctorsRepository>()),
);

class DoctorsBloc {
  final DoctorsRepository doctorsRepository;
  DoctorsBloc(this.doctorsRepository);

  List<Doctor> doctors() => doctorsRepository.getAll();
  Doctor? getById(String? id) =>
      doctors().where((doctor) => doctor.id == id).firstOrNull;
}
