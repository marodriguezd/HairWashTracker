import 'package:flutter/foundation.dart';

/// Stable calendar-day key (`YYYYMMDD`) for set lookups and deduplication.
int dayKeyOf(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

/// Tolerantly parses decoded JSON [rows] into wash events, shared by the
/// storage load and the backup import (audit finding C7).
///
/// One damaged row must not discard the rest of the history: the loaded
/// list is what the next save persists, so dropping everything on a bad
/// row would erase the user's record permanently. [source] names the
/// origin in the skip log line ('wash event', 'backup row').
List<WashEvent> washEventsFromJsonRows(List<dynamic> rows, String source) {
  final events = <WashEvent>[];
  for (final row in rows) {
    if (row is! Map) continue;
    try {
      events.add(WashEvent.fromJson(Map<String, dynamic>.from(row)));
    } catch (e) {
      debugPrint('Skipping invalid $source: $e');
    }
  }
  return events;
}

/// Whole calendar days from [from]'s civil date to [to]'s civil date.
///
/// Comparing the civil dates in UTC, where no clock shift exists, keeps
/// every calendar day worth exactly one day: local `Duration`
/// arithmetic truncates a 23-hour DST day to zero and stretches a
/// 25-hour one, which used to collapse averages twice a year. Single
/// shared implementation — statistics, prediction, widget sync and the
/// stats page all count days through here (audit finding C1).
int civilDayDiff(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

class WashEvent {
  final DateTime date;

  /// Optional free-text note for the wash; `null` when the user wrote
  /// nothing, so "no note" and "blank note" stay the same state everywhere.
  final String? note;

  /// Products used for the wash, in the order the user entered them.
  final List<String> products;

  WashEvent({
    required DateTime date,
    String? note,
    List<String> products = const [],
  }) : date = DateTime(date.year, date.month, date.day, 12, 0, 0),
       note = _normalizeNote(note),
       products = List.unmodifiable(products);

  /// Day identity of this event; matches [dayKeyOf] for any instant that day.
  int get dayKey => dayKeyOf(date);

  /// Whether this wash carries a note or at least one product.
  bool get hasDetails => note != null || products.isNotEmpty;

  static String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Map<String, dynamic> toJson() {
    // Details are written only when present, so a history without notes or
    // products serializes exactly as it did before they existed and stays
    // byte-comparable with backups and stores written by older builds.
    final json = <String, dynamic>{'date': date.toIso8601String()};
    if (note != null) json['note'] = note;
    if (products.isNotEmpty) json['products'] = products;
    return json;
  }

  factory WashEvent.fromJson(Map<String, dynamic> json) {
    // Detail fields are read tolerantly on purpose: a corrupt note or
    // product list must cost the details, never the wash date itself,
    // because the date is the record the whole history is built on.
    final rawNote = json['note'];
    final rawProducts = json['products'];
    return WashEvent(
      date: DateTime.parse(json['date'] as String),
      note: rawNote is String ? rawNote : null,
      products: rawProducts is List
          ? [
              for (final entry in rawProducts)
                if (entry is String && entry.trim().isNotEmpty) entry.trim(),
            ]
          : const [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WashEvent && other.dayKey == dayKey;
  }

  @override
  int get hashCode => dayKey;
}
