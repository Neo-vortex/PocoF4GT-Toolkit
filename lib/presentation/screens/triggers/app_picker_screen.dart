import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/app_list_repository.dart';

/// Lets the user pick which installed app a trigger should launch.
/// Returns the picked [InstalledApp] via `Navigator.pop`, or null if
/// they back out.
class AppPickerScreen extends StatefulWidget {
  const AppPickerScreen({super.key});

  @override
  State<AppPickerScreen> createState() => _AppPickerScreenState();
}

class _AppPickerScreenState extends State<AppPickerScreen> {
  List<InstalledApp>? _apps;
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<AppListRepository>().listLaunchableApps().then((apps) {
      if (mounted) setState(() => _apps = apps);
    });
  }

  @override
  Widget build(BuildContext context) {
    final apps = _apps;
    final filtered = apps == null
        ? const <InstalledApp>[]
        : apps
            .where((a) =>
                _query.isEmpty ||
                a.label.toLowerCase().contains(_query.toLowerCase()) ||
                a.packageName.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: const Text('Choose an app'),
        backgroundColor: context.colors.background,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search apps',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.surfaceRaised,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: apps == null
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No apps found',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final app = filtered[i];
                          return ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.surfaceHighlight,
                              child: Icon(Icons.apps_rounded,
                                  color: AppColors.textSecondary, size: 20),
                            ),
                            title: Text(app.label),
                            subtitle: Text(
                              app.packageName,
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 11.5),
                            ),
                            onTap: () => Navigator.of(context).pop(app),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
