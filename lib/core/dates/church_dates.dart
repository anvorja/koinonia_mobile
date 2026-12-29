import 'package:intl/intl.dart';

/// The agenda is always shown in the church's own time. Colombia is UTC-5 all
/// year, so no time zone database is needed.
DateTime toChurchTime(DateTime date) =>
    date.toUtc().subtract(const Duration(hours: 5));

String formatTime(DateTime date) =>
    DateFormat('h:mm a', 'es_CO').format(toChurchTime(date));

/// An hour written as HH:mm, which has no day.
String describeHour(String time) {
  final [hour, minute, ...] = time.split(':');
  // The church is five hours behind, all year long.
  final instant = DateTime.utc(
    2000,
    1,
    1,
    int.parse(hour) + 5,
    int.parse(minute),
  );
  return formatTime(instant);
}

/// A calendar day without hour, such as a birthday: no time zone moves it.
String formatDate(DateTime day) =>
    DateFormat("d 'de' MMMM 'de' y", 'es_CO').format(day);

/// The way the server writes a calendar day.
String toIsoDay(DateTime day) => DateFormat('yyyy-MM-dd', 'en').format(day);

DateTime _dayOf(DateTime date) {
  final local = toChurchTime(date);
  return DateTime.utc(local.year, local.month, local.day);
}

String formatDay(DateTime date, {DateTime? now}) {
  final day = _dayOf(date);
  final distance = day.difference(_dayOf(now ?? DateTime.now())).inDays;
  if (distance == 0) return 'Hoy';
  if (distance == 1) return 'Mañana';
  final text = DateFormat("EEEE, d 'de' MMMM", 'es_CO').format(day);
  return text[0].toUpperCase() + text.substring(1);
}

List<List<T>> groupByDay<T>(List<T> items, DateTime Function(T) dateOf) {
  final groups = <DateTime, List<T>>{};
  for (final item in items) {
    groups.putIfAbsent(_dayOf(dateOf(item)), () => []).add(item);
  }
  return groups.values.toList();
}
