import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

/// Saves trips, favorites and settings on the device as JSON
/// using shared_preferences (no backend, no cloud database).
class StorageService {
  static const _tripsKey = 'trips';
  static const _favoritesKey = 'favorites';
  static const _settingsKey = 'settings';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Trip>> loadTrips() async {
    final raw = (await _prefs).getString(_tripsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((t) => Trip.fromJson(t as Map<String, dynamic>)).toList();
    } catch (_) {
      return []; // corrupted data: start fresh instead of crashing
    }
  }

  Future<void> saveTrips(List<Trip> trips) async {
    await (await _prefs).setString(_tripsKey, jsonEncode(trips.map((t) => t.toJson()).toList()));
  }

  Future<Set<String>> loadFavorites() async =>
      ((await _prefs).getStringList(_favoritesKey) ?? []).toSet();

  Future<void> saveFavorites(Set<String> ids) async {
    await (await _prefs).setStringList(_favoritesKey, ids.toList());
  }

  Future<Map<String, dynamic>?> loadSettings() async {
    final raw = (await _prefs).getString(_settingsKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSettings(Map<String, dynamic> json) async {
    await (await _prefs).setString(_settingsKey, jsonEncode(json));
  }

  /// Deletes trips and favorites. Settings are kept.
  Future<void> clearUserData() async {
    final prefs = await _prefs;
    await prefs.remove(_tripsKey);
    await prefs.remove(_favoritesKey);
  }
}
