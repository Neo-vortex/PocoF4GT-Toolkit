import 'package:flutter/services.dart';

class InstalledApp {
  final String label;
  final String packageName;

  const InstalledApp({required this.label, required this.packageName});
}

/// Lists launchable apps for the trigger "Launch app" action, via a small
/// platform channel into Android's own PackageManager (see
/// `MainActivity.kt`) — that gives real display labels, which plain root
/// shell (`pm list packages`) can't.
class AppListRepository {
  static const _channel = MethodChannel('f4gt/apps');

  const AppListRepository();

  Future<List<InstalledApp>> listLaunchableApps() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('listLaunchableApps');
      if (raw == null) return const [];
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map((m) => InstalledApp(
                label: (m['label'] as String?) ?? '',
                packageName: (m['package'] as String?) ?? '',
              ))
          .where((a) => a.packageName.isNotEmpty)
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
