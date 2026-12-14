import 'package:dermatosis/repositories/patients_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

final todaysPatientsProvider = Provider<TodaysPatientsProvider>(create: 
  (context) => TodaysPatientsProvider(context.read<PatientsRepository>()),
);

class TodaysPatientsProvider {
  final PatientsRepository patientsRepository;
  TodaysPatientsProvider(this.patientsRepository);
  int get number {
    final today = DateTime.now();
    return patientsRepository
        .getAll()
        .where((patient) => DateUtils.isSameDay(patient.presentation, today))
        .length;
  }
}
