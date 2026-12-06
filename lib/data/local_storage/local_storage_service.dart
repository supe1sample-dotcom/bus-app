import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persistence contract so app state survives restarts and remains testable.
abstract class LocalStorageService {
  Future<void> writeJson(String key, Object value);
  Future<dynamic> readJson(String key);
  Future<void> remove(String key);
}

class StorageKeys {
  const StorageKeys._();

  static const String authSession = 'saferide_bus_auth_session_v1';
  static const String activeTrip = 'saferide_bus_active_trip_v1';
  static const String attendanceRecords = 'saferide_bus_attendance_records_v1';
  static const String globalUndoOrder = 'saferide_bus_undo_order_v1';
  static const String tripHistory = 'saferide_bus_trip_history_v1';
  static const String pendingSyncQueue = 'saferide_bus_pending_sync_queue_v1';
  static const String lastSyncedAt = 'saferide_bus_last_synced_at_v1';
  static const String appSettings = 'saferide_bus_app_settings_v1';
}

/// Device-persistent implementation backed by SharedPreferences.
class SharedPreferencesStorageService implements LocalStorageService {
  SharedPreferencesStorageService([SharedPreferences? prefs]) : _prefs = prefs;

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  Future<void> writeJson(String key, Object value) async {
    final prefs = await _instance;
    await prefs.setString(key, jsonEncode(value));
  }

  @override
  Future<dynamic> readJson(String key) async {
    final prefs = await _instance;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await _instance;
    await prefs.remove(key);
  }
}

/// Deterministic in-memory storage used during automated unit & widget tests
/// to simulate app restarts without touching host filesystem state.
class InMemoryStorageService implements LocalStorageService {
  final Map<String, String> _store = {};

  @override
  Future<void> writeJson(String key, Object value) async {
    _store[key] = jsonEncode(value);
  }

  @override
  Future<dynamic> readJson(String key) async {
    final raw = _store[key];
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}
