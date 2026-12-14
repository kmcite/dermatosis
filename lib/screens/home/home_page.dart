import 'package:dermatosis/business/authentication.dart';
import 'package:dermatosis/business/patients.dart';
import 'package:dermatosis/business/recently_modified.dart';
import 'package:dermatosis/business/settings.dart';
import 'package:dermatosis/business/todays_patients.dart';
import 'package:dermatosis/models/patient.dart';
import 'package:dermatosis/screens/home/add_patient_dialog.dart';
import 'package:dermatosis/screens/patients/patient_tile.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _addPatient(BuildContext context) async {
    final patientsBloc = context.read<PatientsProvider>();
    final patient = await showDialog<Patient>(
      context: context,
      builder: (_) => const AddPatientDialog(),
    );
    if (patient != null) patientsBloc.put(patient);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final authentication = context.watch<AuthenticationProvider>();
    final settings = context.watch<SettingsProvider>();
    final todaysPatients = context.watch<TodaysPatientsProvider>();
    final recentlyModified = context.watch<RecentlyModifiedProvider>();
    final patientsBloc = context.watch<PatientsProvider>();

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final displayName = authentication.name.isEmpty
        ? 'there'
        : authentication.name;
    final clinicName = settings.clinicName.isEmpty
        ? 'Dermatosis Clinic'
        : settings.clinicName;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          children: [
            // — Header —
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting, $displayName',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clinicName,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: Icon(
                    authentication.type == UserType.doctor
                        ? Icons.medical_services_outlined
                        : Icons.person_outline,
                    size: 16,
                  ),
                  label: Text(authentication.type.name),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // — Stats —
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.event_available_outlined,
                    value: '${todaysPatients.number}',
                    label: 'Today',
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.group_outlined,
                    value: '${patientsBloc.patients.length}',
                    label: 'Patients',
                    color: scheme.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.history,
                    value: '${recentlyModified.number}',
                    label: 'Recent',
                    color: scheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // — Quick actions —
            Text(
              'Quick actions',
              style: text.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.1,
              children: [
                _ActionCard(
                  icon: Icons.person_add_alt_1_outlined,
                  label: 'Add patient',
                  color: scheme.primary,
                  onTap: () => _addPatient(context),
                ),
                _ActionCard(
                  icon: Icons.search,
                  label: 'Search',
                  color: scheme.secondary,
                  onTap: () => context.push('/search'),
                ),
                _ActionCard(
                  icon: Icons.group_outlined,
                  label: 'All patients',
                  color: scheme.tertiary,
                  onTap: () => context.push('/patients'),
                ),
                _ActionCard(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  color: scheme.primary,
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // — Recent updates —
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recent updates',
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/patients'),
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    if (recentlyModified.recentlyModifiedPatients.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No recent patient updates.',
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...recentlyModified.recentlyModifiedPatients.map(
                        (patient) => PatientTile(
                          patient: patient,
                          dense: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              label,
              style: text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
