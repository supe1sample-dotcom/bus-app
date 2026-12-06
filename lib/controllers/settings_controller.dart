import 'package:flutter/foundation.dart';

import '../data/local_storage/local_storage_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({required LocalStorageService storage})
      : _storage = storage;

  final LocalStorageService _storage;

  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;

  Future<void> hydrate() async {
    final stored = await _storage.readJson(StorageKeys.appSettings);
    if (stored is Map<String, dynamic>) {
      _isDarkMode = stored['isDarkMode'] as bool? ?? false;
      _notificationsEnabled = stored['notificationsEnabled'] as bool? ?? true;
      _soundEnabled = stored['soundEnabled'] as bool? ?? true;
      _vibrationEnabled = stored['vibrationEnabled'] as bool? ?? true;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    if (_soundEnabled == value) return;
    _soundEnabled = value;
    await _persist();
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    if (_vibrationEnabled == value) return;
    _vibrationEnabled = value;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeJson(StorageKeys.appSettings, {
      'isDarkMode': _isDarkMode,
      'notificationsEnabled': _notificationsEnabled,
      'soundEnabled': _soundEnabled,
      'vibrationEnabled': _vibrationEnabled,
    });
  }
}
