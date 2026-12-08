import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists notice read/unread overrides across app restarts.
class ReadStateStorage {
  ReadStateStorage(this._prefs);

  static const _storageKey = 'notice_read_overrides_v1';

  final SharedPreferences _prefs;

  Map<String, bool> loadOverrides() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return {};

    return decoded.map((key, value) => MapEntry(key, value == true));
  }

  Future<void> saveOverride(String id, bool isRead) async {
    final current = loadOverrides();
    current[id] = isRead;
    await _prefs.setString(_storageKey, jsonEncode(current));
  }

  Future<void> saveOverrides(Map<String, bool> overrides) async {
    final current = loadOverrides()..addAll(overrides);
    await _prefs.setString(_storageKey, jsonEncode(current));
  }

  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
