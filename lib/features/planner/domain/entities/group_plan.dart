import '../../../groups/domain/entities/group.dart';

/// Whoever plans chooses what they want, never how it is calculated.
enum PlanGoal {
  newGroup(
    'NEW_GROUP',
    'Abrir un grupo nuevo',
    'Hasta tres casas donde un grupo ayudaría más.',
  ),
  spread(
    'SPREAD',
    'Repartir a quienes esperan',
    'Lugar para la mayor cantidad posible, en casas nuevas y en grupos que ya '
        'existen.',
  ),
  gaps(
    'GAPS',
    'Ver dónde faltan casas',
    'Los barrios donde hay gente esperando y ninguna casa sirve.',
  );

  const PlanGoal(this.code, this.title, this.text);

  final String code;
  final String title;
  final String text;
}

class PlanSearch {
  const PlanSearch({
    required this.goal,
    required this.day,
    required this.time,
    required this.rhythm,
  });

  final PlanGoal goal;
  final GroupDay day;

  /// HH:mm in the church's time.
  final String time;
  final GroupRhythm rhythm;

  Map<String, Object?> get slot => {
    'day': day.code,
    'time': time,
    'rhythm': rhythm.code,
  };
}

/// A home where a group could begin. The server says why, with fixed phrases.
class ChosenHome {
  const ChosenHome({
    required this.offerId,
    required this.host,
    required this.area,
    required this.why,
  });

  factory ChosenHome.fromJson(Map<String, dynamic> json) => ChosenHome(
    offerId: json['offerId'] as String,
    host: json['host'] as String?,
    area: json['area'] as String?,
    why: [for (final each in json['why'] as List<dynamic>) each as String],
  );

  final String offerId;
  final String? host;
  final String? area;
  final List<String> why;
}

/// A group that already goes on. [people] is null when they are few.
typedef JoinedGroup = ({String id, String name, int? people});

class PlanOption {
  const PlanOption({
    required this.title,
    required this.seated,
    required this.pending,
    required this.homes,
    required this.groups,
  });

  factory PlanOption.fromJson(Map<String, dynamic> json) => PlanOption(
    title: json['title'] as String,
    seated: json['seated'] as int?,
    pending: json['pending'] as int?,
    homes: [
      for (final item in json['homes'] as List<dynamic>)
        ChosenHome.fromJson(item as Map<String, dynamic>),
    ],
    groups: [
      for (final item in json['groups'] as List<dynamic>)
        if (item case {'id': final String id, 'name': final String name})
          (id: id, name: name, people: item['people'] as int?),
    ],
  );

  final String title;
  final int? seated;
  final int? pending;
  final List<ChosenHome> homes;
  final List<JoinedGroup> groups;
}

/// Where a home is missing, told as a neighbourhood.
class PlanZone {
  const PlanZone({
    required this.area,
    required this.people,
    required this.homes,
    required this.close,
  });

  factory PlanZone.fromJson(Map<String, dynamic> json) => PlanZone(
    area: json['area'] as String?,
    people: json['people'] as int,
    homes: json['homes'] as int,
    close: json['close'] as int,
  );

  final String? area;
  final int people;
  final int homes;

  /// Homes offered nearby that do not work for that day.
  final int close;
}

/// A day when more homes would work, at the same hour.
typedef OtherDay = ({GroupDay day, GroupRhythm rhythm, int homes});

/// Quantities only. Each number of people is null when it is small.
class GroupPlan {
  const GroupPlan({
    required this.decides,
    required this.minimum,
    required this.waiting,
    required this.unplaced,
    required this.offered,
    required this.fit,
    this.others = const [],
    required this.options,
    required this.zones,
    required this.scattered,
  });

  factory GroupPlan.fromJson(Map<String, dynamic> json) => GroupPlan(
    decides: json['decides'] as bool,
    minimum: json['minimum'] as int,
    waiting: json['waiting'] as int?,
    unplaced: json['unplaced'] as int?,
    offered: json['offered'] as int,
    fit: json['fit'] as int,
    others: [
      for (final item in json['others'] as List<dynamic>? ?? const [])
        if (item case {'homes': final int homes})
          (
            day: GroupDay.values.firstWhere((each) => each.code == item['day']),
            rhythm: GroupRhythm.of(item['rhythm']),
            homes: homes,
          ),
    ],
    options: [
      for (final item in json['options'] as List<dynamic>)
        PlanOption.fromJson(item as Map<String, dynamic>),
    ],
    zones: [
      for (final item in json['zones'] as List<dynamic>)
        PlanZone.fromJson(item as Map<String, dynamic>),
    ],
    scattered: json['scattered'] as int?,
  );

  /// Only a pastor prepares groups.
  final bool decides;
  final int minimum;
  final int? waiting;
  final int? unplaced;
  final int offered;
  final int fit;
  final List<OtherDay> others;
  final List<PlanOption> options;
  final List<PlanZone> zones;
  final int? scattered;

  String count(int? people) => people == null ? 'menos de $minimum' : '$people';
}
