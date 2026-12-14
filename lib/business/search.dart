import 'package:dermatosis/models/patient.dart';
import 'package:dermatosis/repositories/patients_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

final searchProvider = ChangeNotifierProvider<SearchBloc>(create: 
  (context) => SearchBloc(context.read<PatientsRepository>()),
);

class SearchBloc with ChangeNotifier {
  final PatientsRepository patientsRepository;

  SearchBloc(this.patientsRepository);
  String search = '';
  void set({String? search}) {
    this.search = search ?? this.search;
    notifyListeners();
  }

  List<Patient> get queriedPatients => patientsRepository
      .getAll()
      .where((patient) => patient.name.contains(search))
      .toList();
}
