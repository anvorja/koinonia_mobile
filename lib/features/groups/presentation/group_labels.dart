import '../../../core/dates/church_dates.dart';
import '../domain/entities/group.dart';

String describeWhen(GroupAbout about) =>
    '${about.day.label}, ${describeHour(about.time)}';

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

String describeSpots(int spots) => switch (spots) {
  0 => 'Sin cupos',
  1 => 'Queda 1 cupo',
  _ => 'Quedan $spots cupos',
};

String describeLeaders(List<String> leaders) => leaders.isEmpty
    ? 'Todavía no tiene líder'
    : 'Lidera: ${leaders.join(', ')}';

/// The day of a meeting, which has no hour nor time zone.
String describeDay(DateTime day) =>
    formatDay(DateTime.utc(day.year, day.month, day.day, 17));

/// Where it is now, said to whoever belongs to it.
String describeState(OwnGroup group) => switch (group.state) {
  GroupState.returned => 'El pastor pide un cambio',
  GroupState.rejected => 'No se aprobó',
  GroupState.proposed when group.hostAgreed => 'Un pastor la está revisando',
  GroupState.proposed when group.host != null || group.hosting =>
    'Falta que confirmen la casa',
  GroupState.proposed => 'Falta elegir una casa',
  GroupState.official when group.paused => 'La iglesia lo suspendió por ahora',
  GroupState.official when group.leading => 'Eres líder',
  GroupState.official when group.hosting && group.hostAgreed =>
    'Se reúnen en tu casa',
  GroupState.official => switch (group.status) {
    MemberStatus.inside => 'Estás en este grupo',
    MemberStatus.asked => 'El líder aún no responde',
    MemberStatus.declined => 'Por ahora no estás en este grupo',
    null => 'Aprobado',
  },
};
