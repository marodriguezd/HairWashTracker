import 'package:table_calendar/table_calendar.dart';

/// Stable calendar-day key (`YYYYMMDD`) for set lookups and deduplication.
int dayKeyOf(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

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
      date: DateTime.parse(json['date']),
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
    return other is WashEvent && isSameDay(other.date, date);
  }

  @override
  int get hashCode => dayKey;
}
