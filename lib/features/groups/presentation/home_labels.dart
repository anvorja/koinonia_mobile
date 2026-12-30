import '../../../core/dates/church_dates.dart';
import '../domain/entities/home_offer.dart';

/// What someone offers, one idea in each line.
List<String> describeHome(HomeTerms home, {bool own = false}) {
  final (first, last) = (home.firstDay, home.lastDay);
  final names = [for (final day in home.days) day.label.toLowerCase()];
  final days = names.length < 2
      ? names.join()
      : '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';
  return [
    '${own ? home.availability.own : home.availability.other}'
        '${first == null || last == null ? '' : ': del ${formatDate(first)} al ${formatDate(last)}'}',
    'Caben ${home.capacity} personas',
    '${days[0].toUpperCase()}${days.substring(1)}, de '
        '${describeHour(home.from)} a ${describeHour(home.until)}',
    '${home.frequency.offered}'
        '${home.restWeek ? ', nunca dos semanas seguidas' : ''}',
    home.children ? 'Recibe niños' : 'Sin niños',
    '${home.access.label}. '
        '${home.parking ? 'Hay parqueadero' : 'Sin parqueadero'}',
  ];
}
