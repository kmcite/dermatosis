import 'package:dermatosis/business/search.dart';
import 'package:dermatosis/screens/patients/patient_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final searchBloc = context.watch<SearchBloc>();
    final results = searchBloc.queriedPatients;

    return Scaffold(
      appBar: AppBar(title: const Text('Search patients')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Search',
                hintText: 'Search by patient name…',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: searchBloc.search.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => searchBloc.set(search: ''),
                      ),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (value) => searchBloc.set(search: value),
            ),
          ),
          Expanded(
            child: searchBloc.search.isEmpty
                ? _Hint(
                    icon: Icons.search,
                    title: 'Start typing',
                    subtitle: 'Patient names will appear here.',
                  )
                : results.isEmpty
                ? _Hint(
                    icon: Icons.person_search,
                    title: 'No matches',
                    subtitle: 'Try a different name.',
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        PatientTile(patient: results[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            title,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
