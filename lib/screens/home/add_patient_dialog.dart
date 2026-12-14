import 'package:dermatosis/models/patient.dart';
import 'package:flutter/material.dart';

/// "New patient" dialog; pops with a [Patient] on save.
class AddPatientDialog extends StatefulWidget {
  const AddPatientDialog({super.key});

  @override
  State<AddPatientDialog> createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends State<AddPatientDialog> {
  final _name = TextEditingController();
  final _complaints = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _complaints.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      Patient()
        ..name = _name.text.trim()
        ..complaints = _complaints.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New patient'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'e.g. Jane Smith',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _complaints,
              decoration: const InputDecoration(
                labelText: 'Complaints',
                hintText: 'Reason for visit',
              ),
              minLines: 3,
              maxLines: 6,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Add patient'),
        ),
      ],
    );
  }
}
