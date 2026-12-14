import 'package:dermatosis/business/authentication.dart';
import 'package:dermatosis/business/settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _clinicController = TextEditingController();
  bool _clinicInitialized = false;

  @override
  void dispose() {
    _clinicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final settings = context.watch<SettingsProvider>();
    final authentication = context.watch<AuthenticationProvider>();

    if (!_clinicInitialized) {
      _clinicInitialized = true;
      _clinicController.text = settings.clinicName;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // — Clinic —
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinic',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _clinicController,
                    decoration: const InputDecoration(
                      labelText: 'Clinic / hospital name',
                      hintText: 'e.g. City General Hospital',
                      prefixIcon: Icon(Icons.local_hospital_outlined, size: 20),
                    ),
                    onChanged: (value) => settings.set(clinicName: value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // — Appearance —
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined, size: 18),
                      ),
                    ],
                    selected: {settings.themeMode ?? ThemeMode.system},
                    onSelectionChanged: (selection) =>
                        settings.set(themeMode: selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // — Account —
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(
                        authentication.type == UserType.doctor
                            ? Icons.medical_services_outlined
                            : Icons.person_outline,
                        size: 20,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      authentication.name.isEmpty
                          ? 'Signed in'
                          : authentication.name,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text('${authentication.type.name} account'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.errorContainer,
                      foregroundColor: scheme.onErrorContainer,
                    ),
                    onPressed: authentication.logout,
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // — About —
          Card(
            child: ListTile(
              dense: true,
              leading: Icon(
                Icons.auto_awesome_outlined,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              title: Text(
                'Dermatosis v2.0.0',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
