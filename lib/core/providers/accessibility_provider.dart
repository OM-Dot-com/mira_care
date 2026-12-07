import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final textScaleProvider = NotifierProvider<TextScaleNotifier, double>(() {
  return TextScaleNotifier();
});

class TextScaleNotifier extends Notifier<double> {
  final _storage = const FlutterSecureStorage();
  static const _key = 'text_scale_preference';

  @override
  double build() {
    _loadPreference();
    return 1.0;
  }

  Future<void> _loadPreference() async {
    try {
      final val = await _storage.read(key: _key);
      if (val != null) {
        state = double.tryParse(val) ?? 1.0;
      }
    } catch (_) {}
  }

  Future<void> setScale(double scale) async {
    state = scale;
    try {
      await _storage.write(key: _key, value: scale.toString());
    } catch (_) {}
  }
}

final darkModeProvider = NotifierProvider<DarkModeNotifier, bool>(() {
  return DarkModeNotifier();
});

class DarkModeNotifier extends Notifier<bool> {
  final _storage = const FlutterSecureStorage();
  static const _key = 'dark_mode_preference';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final val = await _storage.read(key: _key);
      if (val != null) {
        state = val == 'true';
      }
    } catch (_) {}
  }

  Future<void> toggle(bool enabled) async {
    state = enabled;
    try {
      await _storage.write(key: _key, value: enabled.toString());
    } catch (_) {}
  }
}

class NotificationPreferences {
  final bool bookingUpdates;
  final bool visitStatusAlerts;
  final bool serviceReminders;

  const NotificationPreferences({
    this.bookingUpdates = true,
    this.visitStatusAlerts = true,
    this.serviceReminders = true,
  });

  NotificationPreferences copyWith({
    bool? bookingUpdates,
    bool? visitStatusAlerts,
    bool? serviceReminders,
  }) {
    return NotificationPreferences(
      bookingUpdates: bookingUpdates ?? this.bookingUpdates,
      visitStatusAlerts: visitStatusAlerts ?? this.visitStatusAlerts,
      serviceReminders: serviceReminders ?? this.serviceReminders,
    );
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPreferences>(() {
      return NotificationPrefsNotifier();
    });

class NotificationPrefsNotifier extends Notifier<NotificationPreferences> {
  final _storage = const FlutterSecureStorage();

  @override
  NotificationPreferences build() {
    _load();
    return const NotificationPreferences();
  }

  Future<void> _load() async {
    try {
      final b = await _storage.read(key: 'pref_booking_updates');
      final v = await _storage.read(key: 'pref_visit_alerts');
      final r = await _storage.read(key: 'pref_reminders');
      state = NotificationPreferences(
        bookingUpdates: b != 'false',
        visitStatusAlerts: v != 'false',
        serviceReminders: r != 'false',
      );
    } catch (_) {}
  }

  Future<void> updatePrefs(NotificationPreferences prefs) async {
    state = prefs;
    try {
      await _storage.write(
        key: 'pref_booking_updates',
        value: prefs.bookingUpdates.toString(),
      );
      await _storage.write(
        key: 'pref_visit_alerts',
        value: prefs.visitStatusAlerts.toString(),
      );
      await _storage.write(
        key: 'pref_reminders',
        value: prefs.serviceReminders.toString(),
      );
    } catch (_) {}
  }
}
