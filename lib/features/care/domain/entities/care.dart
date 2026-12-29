enum Help {
  company('COMPANY', 'Compañía y conversación'),
  prayer('PRAYER', 'Oración o lectura de la Biblia'),
  errands('ERRANDS', 'Mercado, medicinas o vueltas'),
  appointment('APPOINTMENT', 'Ir a una cita médica'),
  house('HOUSE', 'Ayuda en la casa');

  const Help(this.code, this.label);

  static Set<Help> fromCodes(Object? codes) => {
    for (final each in values)
      if ((codes! as List<dynamic>).contains(each.code)) each,
  };

  /// Some of them already have commas.
  static String describe(Set<Help> some) =>
      some.map((each) => each.label).join('; ');

  final String code;
  final String label;
}

enum CareVisitState {
  proposed('PROPOSED', 'Visita propuesta'),
  accepted('ACCEPTED', 'Visita aceptada'),
  declined('DECLINED', 'No quiso la visita'),
  done('DONE', 'Última visita'),
  cancelled('CANCELLED', 'Visita cancelada');

  const CareVisitState(this.code, this.label);

  factory CareVisitState.of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => cancelled);

  final String code;
  final String label;

  bool get isOpen => this == proposed || this == accepted;
}

class CareVisit {
  const CareVisit({
    required this.id,
    required this.day,
    required this.at,
    required this.state,
    required this.companions,
  });

  factory CareVisit.fromJson(Map<String, dynamic> json) => CareVisit(
    id: json['id'] as String,
    day: DateTime.parse(json['day'] as String),
    at: json['at'] as String,
    state: CareVisitState.of(json['status']),
    companions: [
      for (final name in json['companions'] as List<dynamic>)
        name == '' ? 'Sin nombre' : name as String,
    ],
  );

  static CareVisit? maybe(Object? json) => switch (json) {
    final Map<String, dynamic> visit => CareVisit.fromJson(visit),
    _ => null,
  };

  final String id;
  final DateTime day;

  /// HH:mm of the church.
  final String at;
  final CareVisitState state;
  final List<String> companions;
}

typedef CarePerson = ({String id, String name});

List<CarePerson> _people(Object? json) => [
  for (final each in (json! as List<dynamic>).cast<Map<String, dynamic>>())
    (id: each['id'] as String, name: each['name'] as String? ?? 'Sin nombre'),
];

/// What this person asked for.
class OwnCare {
  const OwnCare({
    required this.id,
    required this.help,
    required this.waiting,
    this.responsible,
    this.visit,
    this.people = const [],
  });

  factory OwnCare.fromJson(Map<String, dynamic> json) => OwnCare(
    id: json['id'] as String,
    help: Help.fromCodes(json['help']),
    waiting: json['status'] == 'WAITING',
    responsible: json['responsible'] as String?,
    visit: CareVisit.maybe(json['visit']),
    people: _people(json['people']),
  );

  final String id;
  final Set<Help> help;

  /// Nobody is responsible yet.
  final bool waiting;
  final String? responsible;

  /// The one that has not ended.
  final CareVisit? visit;

  /// Whom something may be reported about.
  final List<CarePerson> people;
}

/// A visit that this person makes. Without the address: opening it leaves a
/// trace, so it is asked for apart.
class AssignedCare {
  const AssignedCare({
    required this.caseId,
    required this.name,
    required this.help,
    required this.visit,
    required this.showsAddress,
    this.responsible,
    this.people = const [],
  });

  factory AssignedCare.fromJson(Map<String, dynamic> json) => AssignedCare(
    caseId: json['caseId'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    help: Help.fromCodes(json['help']),
    visit: CareVisit.fromJson(json['visit'] as Map<String, dynamic>),
    showsAddress: json['showsAddress'] == true,
    responsible: json['responsible'] as String?,
    people: _people(json['people']),
  );

  final String caseId;
  final String name;
  final Set<Help> help;
  final CareVisit visit;
  final bool showsAddress;
  final String? responsible;
  final List<CarePerson> people;
}

class CareCase {
  const CareCase({
    required this.id,
    required this.name,
    required this.help,
    required this.waiting,
    required this.mine,
    required this.usesApp,
    required this.talkPending,
    required this.visitsDone,
    required this.createdAt,
    required this.version,
    this.responsible,
    this.visit,
  });

  factory CareCase.fromJson(Map<String, dynamic> json) => CareCase(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    help: Help.fromCodes(json['help']),
    waiting: json['status'] == 'WAITING',
    mine: json['mine'] == true,
    usesApp: json['usesApp'] == true,
    talkPending: json['talkPending'] == true,
    visitsDone: json['visitsDone'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
    responsible: json['responsible'] as String?,
    visit: CareVisit.maybe(json['visit']),
  );

  final String id;
  final String name;
  final Set<Help> help;
  final bool waiting;

  /// The reader is responsible.
  final bool mine;

  /// They accept the visits themselves.
  final bool usesApp;

  /// A visit ended and nobody asked the person how it went.
  final bool talkPending;
  final int visitsDone;
  final DateTime createdAt;
  final int version;
  final String? responsible;

  /// The newest one.
  final CareVisit? visit;

  /// The first visit is never of one person alone.
  int get needed => visitsDone == 0 ? 2 : 1;
}

class CareDesk {
  const CareDesk({
    required this.cases,
    this.team = const [],
    this.companions = const [],
  });

  factory CareDesk.fromJson(Map<String, dynamic> json) => CareDesk(
    cases: [
      for (final item in json['cases'] as List<dynamic>)
        CareCase.fromJson(item as Map<String, dynamic>),
    ],
    team: _people(json['team']),
    companions: _people(json['companions']),
  );

  final List<CareCase> cases;
  final List<CarePerson> team;

  /// Whom a pastor cleared to be with vulnerable people.
  final List<CarePerson> companions;
}

/// Something that went wrong in a visit.
class CareIncident {
  const CareIncident({
    required this.id,
    required this.person,
    required this.reporter,
    required this.text,
    required this.createdAt,
    this.about,
    this.outcome,
  });

  factory CareIncident.fromJson(Map<String, dynamic> json) => CareIncident(
    id: json['id'] as String,
    person: json['person'] as String? ?? 'una persona sin nombre',
    reporter: json['reporter'] as String? ?? 'alguien sin nombre',
    text: json['text'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    about: json['about'] as String?,
    outcome: json['outcome'] as String?,
  );

  final String id;
  final String person;
  final String reporter;
  final String text;
  final DateTime createdAt;
  final String? about;

  /// Null while nobody reviews it.
  final String? outcome;
}
