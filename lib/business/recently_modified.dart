import 'package:dermatosis/models/patient.dart';
import 'package:dermatosis/repositories/patients_repository.dart';
import 'package:provider/provider.dart';

final recentlyModifiedProvider = Provider<RecentlyModifiedProvider>(create: 
  (context) =>
      RecentlyModifiedProvider(context.read<PatientsRepository>()),
);

/// recently modified patients are patients which are
/// modified recently and at least contains 5 patients.

class RecentlyModifiedProvider {
  final PatientsRepository patientsRepository;
  RecentlyModifiedProvider(this.patientsRepository);
  List<Patient> get recentlyModifiedPatients {
    final now = DateTime.now();
    final patients = patientsRepository
        .getAll()
        .where((patient) => !patient.modifiedOn.isAfter(now))
        .toList()
      ..sort((a, b) => b.modifiedOn.compareTo(a.modifiedOn));
    return patients.take(5).toList();
  }

  int get number => recentlyModifiedPatients.length;
}
