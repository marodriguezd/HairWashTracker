import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/wash_event.dart';

abstract class IDataRepository {
  Future<void> saveWashEvents(List<WashEvent> events);
  Future<List<WashEvent>> loadWashEvents();
  Future<void> clearWashEvents();
}

class SharedPreferencesRepository implements IDataRepository {
  static const String _key = 'wash_events';
  static const String _quarantineKey = 'wash_events_quarantine';

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = events.map((event) => event.toJson()).toList();
    await prefs.setString(_key, jsonEncode(jsonList));
  }

  @override
  Future<List<WashEvent>> loadWashEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];

    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) {
        await _quarantine(prefs, jsonString);
        return [];
      }
      return _parseEvents(decoded);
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

  /// One damaged row must not discard the rest of the history: the loaded list
  /// is what the next save persists, so dropping everything here would erase
  /// the user's record permanently.
  static List<WashEvent> _parseEvents(List<dynamic> rows) {
    final events = <WashEvent>[];
    for (final row in rows) {
      if (row is! Map) continue;
      try {
        events.add(WashEvent.fromJson(Map<String, dynamic>.from(row)));
      } catch (e) {
        debugPrint('Skipping invalid wash event: $e');
      }
    }
    return events;
  }

  @override
  Future<void> clearWashEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    // Clear-all means all: the quarantined corrupt payload is still the
    // user's history in raw form, and leaving it behind would keep data
    // the user explicitly asked to erase (audit finding A8).
    await prefs.remove(_quarantineKey);
  }
}
