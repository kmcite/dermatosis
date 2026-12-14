import 'package:dermatosis/business/patients.dart';
import 'package:dermatosis/models/patient.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientPage extends StatefulWidget {
  const PatientPage(this.patientId, {super.key});
  final String patientId;

  @override
  State<PatientPage> createState() => _PatientPageState();
}

class _PatientPageState extends State<PatientPage> {
  Patient? _patient;
  final _name = TextEditingController();
  final _complaints = TextEditingController();
  final _management = TextEditingController();
  final _diagnosis = TextEditingController();
  final _address = TextEditingController();
  bool _initialized = false;

  Patient get patient => _patient!;

  @override
  void dispose() {
    _name.dispose();
    _complaints.dispose();
    _management.dispose();
    _diagnosis.dispose();
    _address.dispose();
    super.dispose();
  }

  void _put() {
    if (mounted) context.read<PatientsProvider>().put(patient);
  }

  Future<void> _editLesionPatterns(Lesion? lesion) async {
    final patterns = await showDialog<String>(
      context: context,
      builder: (_) => _PatternsDialog(initial: lesion?.patterns ?? ''),
    );
    if (patterns == null || !mounted) return;
    if (lesion == null) {
      patient.lesions.add(Lesion()..patterns = patterns);
    } else {
      lesion.patterns = patterns;
    }
    _put();
  }

  void _setAddress(String value) {
    final town = RegExp(r'^(.+?)(?:[, ]|$)').firstMatch(value)?.group(1);
    final city = RegExp(r',\s*(.+?)(?:[, ]|$)').firstMatch(value)?.group(1);
    final province = RegExp(
      r',\s*(.+?)(?:[, ]|, )',
    ).firstMatch(value)?.group(1);
    final country = RegExp(r',\s*(.+?)$').firstMatch(value)?.group(1);
    patient.address = (Address()
      ..town = town ?? ''
      ..city = city ?? ''
      ..province = province ?? ''
      ..country = country ?? '');
    _put();
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _fmtDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final patientsBloc = context.watch<PatientsProvider>();
    _patient ??= patientsBloc.get(widget.patientId);
    final patient = _patient;

    if (patient == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            'Patient not found',
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    if (!_initialized) {
      _initialized = true;
      _name.text = patient.name;
      _complaints.text = patient.complaints;
      _management.text = patient.management;
      _diagnosis.text = patient.diagnosis;
      _address.text = patient.address?.address ?? '';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(patient.name.isEmpty ? 'Patient' : patient.name),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            style: patient.editing
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                  )
                : null,
            onPressed: () {
              patient.editing = !patient.editing;
              _put();
            },
            icon: Icon(
              patient.editing ? Icons.check : Icons.edit_outlined,
              size: 18,
            ),
            label: Text(patient.editing ? 'Done editing' : 'Edit patient'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // — Details —
          _SectionCard(
            title: 'Details',
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline, size: 20),
                ),
                textInputAction: TextInputAction.next,
                onChanged: (v) {
                  patient.name = v;
                  _put();
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _complaints,
                decoration: const InputDecoration(labelText: 'Complaints'),
                minLines: 2,
                maxLines: 5,
                onChanged: (v) {
                  patient.complaints = v;
                  _put();
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _management,
                decoration: const InputDecoration(labelText: 'Management'),
                minLines: 3,
                maxLines: 6,
                onChanged: (v) {
                  patient.management = v;
                  _put();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // — Lesions —
          _SectionCard(
            title: 'Lesions',
            trailing: IconButton(
              tooltip: 'Add lesion',
              onPressed: () => _editLesionPatterns(null),
              icon: const Icon(Icons.add, size: 20),
            ),
            children: [
              if (patient.lesions.isEmpty)
                Text(
                  'No lesions recorded.',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                ...patient.lesions.map(
                  (lesion) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.healing_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                    title: Text(
                      lesion.patterns.isEmpty
                          ? 'Untitled lesion'
                          : lesion.patterns,
                      style: text.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'Tap to edit',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    onTap: () => _editLesionPatterns(lesion),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // — Diagnosis —
          _SectionCard(
            title: 'Diagnosis',
            children: [
              TextField(
                controller: _diagnosis,
                decoration: const InputDecoration(labelText: 'Diagnosis'),
                minLines: 2,
                maxLines: 4,
                onChanged: (v) {
                  patient.diagnosis = v;
                  _put();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // — Details —
          _SectionCard(
            title: 'Details',
            children: [
              TextField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  hintText: 'Town, City, Province, Country',
                ),
                minLines: 2,
                maxLines: 3,
                onChanged: _setAddress,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  patient.gender
                      ? Icons.male_outlined
                      : Icons.female_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                title: const Text('Gender'),
                subtitle: Text(patient.gender ? 'Male' : 'Female'),
                value: patient.gender,
                onChanged: (value) {
                  patient.gender = value;
                  _put();
                },
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.cake_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                title: const Text('Date of birth'),
                subtitle: Text(_fmtDate(patient.dateOfBirth)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _PatternsDialog extends StatefulWidget {
  const _PatternsDialog({required this.initial});

  final String initial;

  @override
  State<_PatternsDialog> createState() => _PatternsDialogState();
}

class _PatternsDialogState extends State<_PatternsDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lesion patterns'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Patterns',
          hintText: 'Describe the lesion patterns…',
        ),
        minLines: 4,
        maxLines: 8,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
