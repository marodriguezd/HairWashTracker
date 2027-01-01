import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wash_event.freezed.dart';

/// Stable calendar-day key (`YYYYMMDD`) for set lookups and deduplication.
int dayKeyOf(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

/// Tolerantly parses decoded JSON [rows] into wash events, shared by the
/// storage load and the backup import.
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
      if (kDebugMode) debugPrint('Skipping invalid $source: $e');
    }
  }
  return events;
}

/// The kind of a wash, as a closed vocabulary (design round of 1 Jan
/// 2027, decision 2): a plain wash, a wash with a hair mask, or a wash
/// with a deeper treatment.
///
/// The value names are part of the persisted format — they are written
/// into the store and into backups — so they must never be renamed, the
/// same rule the legacy theme-preset names already follow. Anything that
/// is not [simple] counts as a "treated" wash for the calendar marker
/// and the mask statistics (decisions 5 and 6).
enum WashKind { simple, mask, treatment }

/// Whole calendar days from [from]'s civil date to [to]'s civil date.
///
/// Comparing the civil dates in UTC, where no clock shift exists, keeps
/// every calendar day worth exactly one day: local `Duration`
/// arithmetic truncates a 23-hour DST day to zero and stretches a
/// 25-hour one, which used to collapse averages twice a year. Single
/// shared implementation — statistics, prediction, widget sync and the
/// stats page all count days through here.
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

    /// The kind of wash. [WashKind.simple] is the default everywhere:
    /// quick logging paths (calendar tap, widget, shortcut) record a
    /// simple wash without asking, and a stored event without the field
    /// reads back as simple (design decisions 3 and 4).
    @Default(WashKind.simple) WashKind kind,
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
    WashKind kind = WashKind.simple,
  }) {
    return WashEvent(
      date: DateTime(date.year, date.month, date.day, 12, 0, 0),
      note: _normalizeNote(note),
      products: List.unmodifiable(products),
      kind: kind,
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
      kind: _kindFromJson(json['kind']),
    );
  }

  /// Reads the persisted kind tolerantly, like every detail field: a
  /// missing or unknown value is a simple wash, never a lost date. The
  /// unknown case is what an older build's data or a hand-edited backup
  /// can contain; the vocabulary is closed, so anything outside it
  /// cannot be honoured.
  static WashKind _kindFromJson(Object? raw) {
    if (raw is! String) return WashKind.simple;
    for (final value in WashKind.values) {
      if (value.name == raw) return value;
    }
    return WashKind.simple;
  }

  /// Day identity of this event; matches [dayKeyOf] for any instant that day.
  int get dayKey => dayKeyOf(date);

  /// Whether this wash carries a note or at least one product.
  bool get hasDetails => note != null || products.isNotEmpty;

  /// Whether this wash was more than a plain wash (mask or treatment).
  /// The calendar marker and the mask statistics both key on this single
  /// predicate so they can never disagree about what "treated" means.
  bool get isTreated => kind != WashKind.simple;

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
    // A simple wash writes no kind field: it is the state every history
    // written before the field existed is already in, so those stores
    // and backups stay byte-identical after this feature lands.
    if (kind != WashKind.simple) json['kind'] = kind.name;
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
