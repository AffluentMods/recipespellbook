import 'dart:convert';

import '../database/database.dart';

/// One planned meal as a calendar event.
class MealEvent {
  /// The planned meal's id. The event keeps it, so that sending the plan
  /// again updates the calendar instead of filling it twice.
  final String id;
  final String title;
  final String details;

  /// Local time.
  final DateTime start;
  final Duration length;

  /// When the meal was last changed.
  final DateTime updatedAt;

  const MealEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.updatedAt,
    this.details = '',
    this.length = const Duration(hours: 1),
  });
}

/// The time [meal] is planned for on its day, or its usual hour ([usual],
/// minutes after midnight) when none was set. Built from calendar fields, so
/// it is the right hour on a day the clocks change.
DateTime mealStart(MealPlan meal, int usual) {
  final d = meal.date;
  final t = meal.time;
  return DateTime(d.year, d.month, d.day, t?.hour ?? usual ~/ 60, t?.minute ?? usual % 60);
}

/// [events] as an iCalendar file (RFC 5545). Times are written in UTC: every
/// calendar turns them into its own zone, and a meal at six is at six on
/// both sides of a clock change.
String buildMealCalendar(Iterable<MealEvent> events, {required String calendarName, DateTime? now}) {
  final stamp = _utc(now ?? DateTime.now());
  final lines = <String>[
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Affluent Labs//Recipe Spellbook//EN',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'X-WR-CALNAME:${_text(calendarName)}',
    for (final e in events) ...[
      'BEGIN:VEVENT',
      'UID:${_text(e.id)}@recipespellbook.app',
      'DTSTAMP:$stamp',
      'LAST-MODIFIED:${_utc(e.updatedAt)}',
      // A calendar takes a later version of an event only with a higher
      // number: minutes since 2020, which stays small enough for all.
      'SEQUENCE:${_version(e.updatedAt)}',
      'DTSTART:${_utc(e.start)}',
      'DTEND:${_utc(e.start.toUtc().add(e.length))}',
      'SUMMARY:${_text(e.title)}',
      if (e.details.isNotEmpty) 'DESCRIPTION:${_text(e.details)}',
      'TRANSP:TRANSPARENT',
      'END:VEVENT',
    ],
    'END:VCALENDAR',
  ];
  return lines.map((l) => '${_fold(l)}\r\n').join();
}

int _version(DateTime t) {
  final minutes = t.toUtc().difference(DateTime.utc(2020)).inMinutes;
  return minutes < 0 ? 0 : minutes;
}

String _utc(DateTime t) {
  final u = t.toUtc();
  String two(int n) => '$n'.padLeft(2, '0');
  return '${'${u.year}'.padLeft(4, '0')}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
}

String _text(String s) => s
    .replaceAll('\\', '\\\\')
    .replaceAll(';', '\\;')
    .replaceAll(',', '\\,')
    .replaceAll(RegExp(r'\r\n?|\n'), '\\n')
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '');

/// Lines may be 75 bytes long; the rest goes on lines that start with a
/// space. Never cut inside a character.
String _fold(String line) {
  if (utf8.encode(line).length <= 75) return line;
  final out = StringBuffer();
  var used = 0;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    if (used + size > 75) {
      out.write('\r\n ');
      used = 1;
    }
    out.write(char);
    used += size;
  }
  return out.toString();
}
