import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool notificationsEnabled;
  final int notificationHour;
  final int notificationMinute;

  const AppSettings({
    this.notificationsEnabled = false,
    this.notificationHour = 20,
    this.notificationMinute = 0,
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    int? notificationHour,
    int? notificationMinute,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      notificationsEnabled: prefs.getBool('notifications_enabled') ?? false,
      notificationHour: prefs.getInt('notification_hour') ?? 20,
      notificationMinute: prefs.getInt('notification_minute') ?? 0,
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    final current = state.valueOrNull ?? const AppSettings();
    state = AsyncData(current.copyWith(notificationsEnabled: enabled));
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notification_hour', hour);
    await prefs.setInt('notification_minute', minute);
    final current = state.valueOrNull ?? const AppSettings();
    state = AsyncData(
        current.copyWith(notificationHour: hour, notificationMinute: minute));
  }
}

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
