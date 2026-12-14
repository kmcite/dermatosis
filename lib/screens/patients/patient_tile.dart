import 'package:dermatosis/models/patient.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PatientTile extends StatelessWidget {
  final Patient patient;
  final bool dense;

  const PatientTile({
    super.key,
    required this.patient,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    if (dense) {
      return ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: _InitialsAvatar(name: patient.name, small: true),
        title: Text(
          patient.name.isEmpty ? 'Unnamed patient' : patient.name,
          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          patient.complaints.isEmpty
              ? 'No complaints recorded'
              : patient.complaints,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: 18,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => context.push('/patients/${patient.id}'),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: _InitialsAvatar(name: patient.name),
        title: Text(
          patient.name.isEmpty ? 'Unnamed patient' : patient.name,
          style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          patient.complaints.isEmpty
              ? 'No complaints recorded'
              : patient.complaints,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => context.push('/patients/${patient.id}'),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.name, this.small = false});

  final String name;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();
    final size = small ? 32.0 : 44.0;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initials,
        style: text.bodySmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
