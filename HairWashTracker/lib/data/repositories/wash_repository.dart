import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/wash_event.dart';

/// Owns the persisted wash history: the single source of truth every
/// feature reads and writes, backed by one SharedPreferences string.
///
/// The stored format is a JSON list of [WashEvent.toJson] maps under the
/// `wash_events` key; it predates this class's shape and must not change,
/// because installed apps and the widget's background isolate both read
/// and write it as-is.
class WashRepository {
  static const String _key = 'wash_events';
  static const String _quarantineKey = 'wash_events_quarantine';

  Future<void> saveWashEvents(List<WashEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = events.map((event) => event.toJson()).toList();
    await prefs.setString(_key, jsonEncode(jsonList));
  }

  Future<List<WashEvent>> loadWashEvents() async {
    final prefs = await SharedPreferences.getInstance();
    // The legacy API serves reads from a per-isolate cache. The widget's
    // background callback writes through its own isolate, and without a
    // reload those writes stay invisible here: the running app kept its
    // startup snapshot and its resume refresh re-read that snapshot
    // (audit finding A3, confirmed on hardware against 1.2.0). Reloading
    // first makes every load see the latest stored value.
    await prefs.reload();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        await _quarantine(prefs, jsonString);
        return [];
      }
      return washEventsFromJsonRows(decoded, 'wash event');
    } catch (e) {
      debugPrint('Error loading wash events: $e');
      await _quarantine(prefs, jsonString);
      return [];
    }
  }

  /// Preserves a store that no longer decodes as a list of events before the
  /// empty fallback takes over: the next save would otherwise overwrite the
  /// only copy of the history with no trace of what was lost. Only the first
  /// corrupt payload is kept, because it is the closest evidence of what the
  /// store originally held; later corruption adds nothing.
  static Future<void> _quarantine(
    SharedPreferences prefs,
    String rawContent,
  ) async {
    if (prefs.getString(_quarantineKey) == null) {
      await prefs.setString(_quarantineKey, rawContent);
    }
  }

  Future<void> clearWashEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    // Clear-all means all: the quarantined corrupt payload is still the
    // user's history in raw form, and leaving it behind would keep data
    // the user explicitly asked to erase (audit finding A8).
    await prefs.remove(_quarantineKey);
  }
}
