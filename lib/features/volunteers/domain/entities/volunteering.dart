enum Risk {
  none('NONE', 'No es una tarea delicada'),
  minors('MINORS', 'Con niños o adolescentes'),
  vulnerable('VULNERABLE', 'Con personas vulnerables'),
  money('MONEY', 'Con dinero'),
  driving('DRIVING', 'Llevar personas en carro'),
  medicines('MEDICINES', 'Revisar medicinas'),
  store('STORE', 'Llevar el inventario de donaciones'),
  emergency('EMERGENCY', 'Activar y dirigir emergencias'),
  rescue('RESCUE', 'Ir a ayudar en emergencias');

  const Risk(this.code, this.label);

  final String code;
  final String label;

  static Risk of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

enum ServiceState {
  open('OPEN'),
  closed('CLOSED'),
  cancelled('CANCELLED');

  const ServiceState(this.code);

  final String code;

  static ServiceState? of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull;
}

enum OfferStatus {
  asked('ASKED'),
  assigned('ASSIGNED'),
  declined('DECLINED');

  const OfferStatus(this.code);

  final String code;

  static OfferStatus? of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull;
}

/// What is still missing before offering oneself.
enum VolunteerNeed {
  consent,
  adult;

  static VolunteerNeed? of(Object? code) => switch (code) {
    'CONSENT' => consent,
    'ADULT' => adult,
    _ => null,
  };
}

/// What someone needs to know before deciding.
class ServiceAbout {
  const ServiceAbout({
    required this.title,
    required this.tasks,
    required this.schedule,
    required this.place,
    required this.capacity,
    required this.until,
    this.needs,
    this.chat,
  });

  factory ServiceAbout.fromJson(Map<String, dynamic> json) => ServiceAbout(
    title: json['title'] as String,
    tasks: json['tasks'] as String,
    schedule: json['schedule'] as String,
    place: json['place'] as String,
    capacity: json['capacity'] as int,
    until: DateTime.parse(json['until'] as String),
    needs: json['needs'] as String?,
    chat: json['chat'] as String?,
  );

  final String title;
  final String tasks;
  final String schedule;
  final String place;
  final int capacity;

  /// Last day to offer oneself.
  final DateTime until;
  final String? needs;

  /// WhatsApp group, only for those who serve and who organizes.
  final String? chat;
}

class Service {
  const Service({
    required this.id,
    required this.about,
    required this.ministry,
    required this.leaders,
    required this.risk,
    required this.spots,
    required this.receives,
    this.ended,
    this.endedWhy,
    this.status,
    this.leading = false,
    this.cleared = false,
  });

  factory Service.fromJson(Map<String, dynamic> json) => Service(
    id: json['id'] as String,
    about: ServiceAbout.fromJson(json),
    ministry: json['ministry'] as String,
    leaders: [
      for (final name in json['leaders'] as List<dynamic>)
        name as String? ?? 'Sin nombre',
    ],
    risk: Risk.of(json['risk']),
    spots: json['spots'] as int,
    receives: json['receives'] == true,
    ended: ServiceState.of(json['ended']),
    endedWhy: json['endedWhy'] as String?,
    status: OfferStatus.of(json['status']),
    leading: json['leading'] == true,
    cleared: json['cleared'] == true,
  );

  final String id;
  final ServiceAbout about;
  final String ministry;
  final List<String> leaders;
  final Risk risk;
  final int spots;
  final bool receives;

  /// Null while it is open.
  final ServiceState? ended;
  final String? endedWhy;
  final OfferStatus? status;
  final bool leading;

  /// This person may do what is delicate about it.
  final bool cleared;

  bool get serving => status == OfferStatus.assigned;
}

/// What a pastor lets this person do, and what was written about it.
class OwnClearance {
  const OwnClearance({
    required this.risk,
    required this.until,
    required this.basis,
  });

  factory OwnClearance.fromJson(Map<String, dynamic> json) => OwnClearance(
    risk: Risk.of(json['risk']),
    until: DateTime.parse(json['until'] as String),
    basis: json['basis'] as String,
  );

  final Risk risk;
  final DateTime until;
  final String basis;
}

class VolunteerBoard {
  const VolunteerBoard({
    required this.services,
    this.cleared = const [],
    this.need,
  });

  factory VolunteerBoard.fromJson(Map<String, dynamic> json) => VolunteerBoard(
    services: [
      for (final item in json['services'] as List<dynamic>)
        Service.fromJson(item as Map<String, dynamic>),
    ],
    cleared: [
      for (final item in json['cleared'] as List<dynamic>)
        OwnClearance.fromJson(item as Map<String, dynamic>),
    ],
    need: VolunteerNeed.of(json['need']),
  );

  final List<Service> services;
  final List<OwnClearance> cleared;
  final VolunteerNeed? need;
}

class Ministry {
  const Ministry({required this.id, required this.name});

  factory Ministry.fromJson(Map<String, dynamic> json) =>
      Ministry(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}

class OrganizedService {
  const OrganizedService({
    required this.id,
    required this.about,
    required this.ministry,
    required this.risk,
    required this.state,
    required this.assigned,
    required this.waiting,
    required this.version,
    this.endedWhy,
  });

  factory OrganizedService.fromJson(Map<String, dynamic> json) =>
      OrganizedService(
        id: json['id'] as String,
        about: ServiceAbout.fromJson(json),
        ministry: json['ministry'] as String,
        risk: Risk.of(json['risk']),
        state: ServiceState.of(json['status'])!,
        assigned: json['assigned'] as int,
        waiting: json['waiting'] as int,
        version: json['version'] as int,
        endedWhy: json['endedWhy'] as String?,
      );

  final String id;
  final ServiceAbout about;
  final String ministry;
  final Risk risk;
  final ServiceState state;
  final int assigned;
  final int waiting;
  final int version;
  final String? endedWhy;

  bool get open => state == ServiceState.open;
}

class ServiceDesk {
  const ServiceDesk({required this.ministries, required this.services});

  factory ServiceDesk.fromJson(Map<String, dynamic> json) => ServiceDesk(
    ministries: [
      for (final item in json['ministries'] as List<dynamic>)
        Ministry.fromJson(item as Map<String, dynamic>),
    ],
    services: [
      for (final item in json['services'] as List<dynamic>)
        OrganizedService.fromJson(item as Map<String, dynamic>),
    ],
  );

  final List<Ministry> ministries;
  final List<OrganizedService> services;
}

class ServiceDraft {
  const ServiceDraft({
    required this.title,
    required this.tasks,
    required this.needs,
    required this.schedule,
    required this.place,
    required this.capacity,
    required this.until,
    required this.chat,
  });

  final String title;
  final String tasks;
  final String needs;
  final String schedule;
  final String place;
  final int capacity;
  final DateTime until;
  final String chat;
}

class Volunteer {
  const Volunteer({
    required this.accountId,
    required this.name,
    required this.code,
    required this.status,
    required this.cleared,
    required this.since,
    this.message,
  });

  factory Volunteer.fromJson(Map<String, dynamic> json) => Volunteer(
    accountId: json['accountId'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    status: OfferStatus.of(json['status'])!,
    cleared: json['cleared'] == true,
    since: DateTime.parse(json['since'] as String),
    message: json['message'] as String?,
  );

  final String accountId;
  final String name;
  final String code;
  final OfferStatus status;
  final bool cleared;
  final DateTime since;
  final String? message;
}
