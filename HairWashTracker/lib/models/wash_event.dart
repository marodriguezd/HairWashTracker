import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wash_event.freezed.dart';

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

/// A single logged wash, on the freezed codegen adopted by the MVVM
/// migration — with two deliberate carve-outs from the generated
/// defaults, because both are load-bearing behavior:
///
/// - Equality stays the wash's calendar-day identity alone
///   (`@Freezed(equal: false)` plus the hand-written `==` below): two
///   entries for the same day are the same wash even when their details
///   differ, and deduplication across storage, import and the widget
///   relies on exactly that.
/// - The JSON format stays hand-written (see [WashEvent.fromJson] and
///   [WashEvent.toJson]): generated serialization would write absent
///   details as explicit nulls and reject corrupt detail fields, which
///   breaks byte parity with backups written by older builds and the
///   tolerant-import rule that a damaged detail must never cost the
///   wash date itself.
@Freezed(equal: false)
abstract class WashEvent with _$WashEvent {
  const WashEvent._();

  const factory WashEvent({
    required DateTime date,

    /// Optional free-text note for the wash; `null` when the user wrote
    /// nothing, so "no note" and "blank note" stay the same state everywhere.
    String? note,

    /// Products used for the wash, in the order the user entered them.
    @Default(<String>[]) List<String> products,
  }) = _WashEvent;

  /// The construction path production code uses: it applies the
  /// normalizations the pre-freezed hand-written constructor enforced,
  /// so every stored event is anchored to local noon (the calendar day
  /// survives DST and timezone shifts), a blank note collapses to
  /// `null`, and the products list is copied into an unmodifiable one
  /// the caller cannot mutate afterwards. The generated factory above
  /// stays the low-level constructor and stores what it is given.
  factory WashEvent.create({
    required DateTime date,
    String? note,
    List<String> products = const [],
  }) {
    return WashEvent(
      date: DateTime(date.year, date.month, date.day, 12, 0, 0),
      note: _normalizeNote(note),
      products: List.unmodifiable(products),
    );
  }

  factory WashEvent.fromJson(Map<String, dynamic> json) {
    // Detail fields are read tolerantly on purpose: a corrupt note or
    // product list must cost the details, never the wash date itself,
    // because the date is the record the whole history is built on.
    final rawNote = json['note'];
    final rawProducts = json['products'];
    return WashEvent.create(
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WashEvent && other.dayKey == dayKey;
  }

  @override
  int get hashCode => dayKey;
}
