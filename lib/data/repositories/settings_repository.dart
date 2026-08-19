import 'package:shared_preferences/shared_preferences.dart';

import '../models/led_profile.dart';
import '../models/trigger_profile.dart';

class SettingsRepository {
  static const _profileKey = 'led_profile_v1';
  static const _daemonWasRunningKey = 'daemon_was_running_v1';
  static const _triggerProfileKey = 'trigger_profile_v1';
  static const _triggerDaemonWasRunningKey = 'trigger_daemon_was_running_v1';

  Future<LedProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return LedProfile.defaults;
    try {
      return LedProfile.decode(raw);
    } catch (_) {
      return LedProfile.defaults;
    }
  }

  Future<void> saveProfile(LedProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, profile.encode());
  }

  Future<void> setDaemonWasRunning(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_daemonWasRunningKey, value);
  }

  Future<bool> getDaemonWasRunning() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_daemonWasRunningKey) ?? false;
  }

  Future<TriggerProfile> loadTriggerProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_triggerProfileKey);
    if (raw == null) return TriggerProfile.defaults;
    try {
      return TriggerProfile.decode(raw);
    } catch (_) {
      return TriggerProfile.defaults;
    }
  }

  Future<void> saveTriggerProfile(TriggerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_triggerProfileKey, profile.encode());
  }

  Future<void> setTriggerDaemonWasRunning(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_triggerDaemonWasRunningKey, value);
  }

  Future<bool> getTriggerDaemonWasRunning() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_triggerDaemonWasRunningKey) ?? false;
  }
}
