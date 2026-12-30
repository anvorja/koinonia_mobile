import '../../../../core/dates/church_dates.dart';
import 'group.dart';

enum HomeAvailability {
  always('ALWAYS', 'Sí, siempre', 'Siempre'),
  sometimes('SOMETIMES', 'De vez en cuando', 'De vez en cuando'),
  dates('DATES', 'Solo en ciertas fechas', 'Solo en ciertas fechas'),
  askFirst(
    'ASK_FIRST',
    'Primero hablen conmigo',
    'Primero hablen con la persona',
  );

  const HomeAvailability(this.code, this.own, this.other);

  final String code;

  /// Said by who offers it.
  final String own;

  /// Said about somebody else.
  final String other;
}

enum HomeFrequency {
  everyWeek('EVERY_WEEK', 'Cada semana'),
  twiceAMonth('TWICE_A_MONTH', 'Hasta dos veces al mes'),
  onceAMonth('ONCE_A_MONTH', 'Una vez al mes'),
  lastWeek('LAST_WEEK', 'Solo la última semana del mes');

  const HomeFrequency(this.code, this.label);

  final String code;
  final String label;
}

enum HomeAccess {
  noStairs('NO_STAIRS', 'Sin escaleras'),
  elevator('ELEVATOR', 'Hay ascensor'),
  stairs('STAIRS', 'Hay escaleras');

  const HomeAccess(this.code, this.label);

  final String code;
  final String label;
}

enum HomeStatus {
  waiting('WAITING'),
  approved('APPROVED'),
  returned('RETURNED');

  const HomeStatus(this.code);

  final String code;
}

/// What they can and cannot. Whoever plans a meeting respects all of it.
class HomeTerms {
  const HomeTerms({
    required this.availability,
    required this.capacity,
    required this.days,
    required this.from,
    required this.until,
    required this.frequency,
    required this.restWeek,
    required this.children,
    required this.parking,
    required this.access,
    this.firstDay,
    this.lastDay,
  });

  factory HomeTerms.fromJson(Map<String, dynamic> json) => HomeTerms(
    availability: HomeAvailability.values.firstWhere(
      (each) => each.code == json['availability'],
    ),
    capacity: json['capacity'] as int,
    days: {
      for (final day in GroupDay.values)
        if ((json['days'] as List<dynamic>).contains(day.code)) day,
    },
    from: json['from'] as String,
    until: json['until'] as String,
    frequency: HomeFrequency.values.firstWhere(
      (each) => each.code == json['frequency'],
    ),
    restWeek: json['restWeek'] as bool,
    children: json['children'] as bool,
    parking: json['parking'] as bool,
    access: HomeAccess.values.firstWhere((each) => each.code == json['access']),
    firstDay: _day(json['firstDay']),
    lastDay: _day(json['lastDay']),
  );

  final HomeAvailability availability;
  final int capacity;
  final Set<GroupDay> days;

  /// HH:mm in the church's time.
  final String from;
  final String until;
  final HomeFrequency frequency;

  /// Never two weeks in a row.
  final bool restWeek;
  final bool children;
  final bool parking;
  final HomeAccess access;

  /// Only for certain dates.
  final DateTime? firstDay;
  final DateTime? lastDay;

  Map<String, Object?> toJson() => {
    'availability': availability.code,
    'capacity': capacity,
    'days': [for (final day in days) day.code],
    'from': from,
    'until': until,
    'frequency': frequency.code,
    'restWeek': restWeek,
    'children': children,
    'parking': parking,
    'access': access.code,
    'firstDay': firstDay == null ? null : toIsoDay(firstDay!),
    'lastDay': lastDay == null ? null : toIsoDay(lastDay!),
  };

  static DateTime? _day(Object? text) =>
      text == null ? null : DateTime.parse(text as String);
}

class HomeOffer {
  const HomeOffer({
    required this.terms,
    required this.status,
    required this.paused,
    required this.note,
    required this.createdAt,
    required this.version,
  });

  factory HomeOffer.fromJson(Map<String, dynamic> json) => HomeOffer(
    terms: HomeTerms.fromJson(json),
    status: HomeStatus.values.firstWhere((each) => each.code == json['status']),
    paused: json['paused'] as bool,
    note: json['note'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
  );

  final HomeTerms terms;
  final HomeStatus status;
  final bool paused;

  /// Why the pastor did not approve it.
  final String? note;
  final DateTime createdAt;
  final int version;
}

class OwnHome {
  const OwnHome({this.need, this.area, this.offer});

  factory OwnHome.fromJson(Map<String, dynamic> json) => OwnHome(
    need: switch (json['need']) {
      null => null,
      'ADULT' => GroupNeed.adult,
      _ => GroupNeed.consent,
    },
    area: json['area'] as String?,
    offer: switch (json['offer']) {
      final Map<String, dynamic> offer => HomeOffer.fromJson(offer),
      _ => null,
    },
  );

  final GroupNeed? need;

  /// Null when the neighborhood is not known.
  final String? area;
  final HomeOffer? offer;
}

/// Without the address, which nobody asked for yet.
class OfferedHome {
  const OfferedHome({
    required this.id,
    required this.host,
    required this.area,
    required this.own,
    required this.offer,
  });

  factory OfferedHome.fromJson(Map<String, dynamic> json) => OfferedHome(
    id: json['id'] as String,
    host: json['host'] as String?,
    area: json['area'] as String?,
    own: json['own'] as bool,
    offer: HomeOffer.fromJson(json['offer'] as Map<String, dynamic>),
  );

  final String id;
  final String? host;
  final String? area;

  /// The reader offers it, so another pastor decides.
  final bool own;
  final HomeOffer offer;
}

class HomeDesk {
  const HomeDesk({required this.decides, required this.homes});

  /// What waits comes first.
  factory HomeDesk.fromJson(Map<String, dynamic> json) {
    final homes = [
      for (final item in json['offers'] as List<dynamic>)
        OfferedHome.fromJson(item as Map<String, dynamic>),
    ];
    return HomeDesk(
      decides: json['decides'] as bool,
      homes: [
        for (final status in HomeStatus.values)
          ...homes.where((home) => home.offer.status == status),
      ],
    );
  }

  /// Only a pastor approves them.
  final bool decides;
  final List<OfferedHome> homes;
}
