enum Area {
  study('STUDY', 'Estudio'),
  work('WORK', 'Trabajo'),
  trade('TRADE', 'Oficios');

  const Area(this.code, this.label);

  final String code;
  final String label;

  static Set<Area> fromCodes(Object? codes) => {
    for (final each in values)
      if ((codes! as List<dynamic>).contains(each.code)) each,
  };

  static String describe(Set<Area> some) =>
      some.map((each) => each.label).join(', ');
}

/// What the office said about something that someone wants to teach.
enum Review {
  waiting('WAITING'),
  published('PUBLISHED'),
  rejected('REJECTED'),
  cancelled('CANCELLED');

  const Review(this.code);

  final String code;

  static Review of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

enum MentoringState {
  asked('ASKED'),
  proposed('PROPOSED'),
  active('ACTIVE'),
  declined('DECLINED'),
  ended('ENDED');

  const MentoringState(this.code);

  final String code;

  static MentoringState of(Object? code) =>
      values.firstWhere((each) => each.code == code);
}

String countWeeks(int weeks) => weeks == 1 ? '1 semana' : '$weeks semanas';

List<T> _all<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final each in json! as List<dynamic>) read(each as Map<String, dynamic>),
];

/// A minor that the reader represents.
typedef Ward = ({String id, String name});

/// Hours are those of the church, written without zone.
class WorkshopDetails {
  const WorkshopDetails({
    required this.title,
    required this.about,
    required this.place,
    required this.startsAt,
    required this.endsAt,
    required this.capacity,
    this.minors = false,
  });

  factory WorkshopDetails.fromJson(Map<String, dynamic> json) =>
      WorkshopDetails(
        title: json['title'] as String,
        about: json['about'] as String,
        place: json['place'] as String,
        startsAt: json['startsAt'] as String,
        endsAt: json['endsAt'] as String,
        capacity: json['capacity'] as int,
        minors: json['minors'] == true,
      );

  final String title;
  final String about;
  final String place;

  /// yyyy-MM-ddTHH:mm
  final String startsAt;
  final String endsAt;
  final int capacity;
  final bool minors;

  /// Colombia has no summer time.
  DateTime get start => DateTime.parse('$startsAt-05:00');
  DateTime get end => DateTime.parse('$endsAt-05:00');
}

class Seat {
  const Seat({
    required this.id,
    this.minorId,
    this.minorName,
    this.waiting = 0,
  });

  factory Seat.fromJson(Map<String, dynamic> json) => Seat(
    id: json['id'] as String,
    minorId: json['minorId'] as String?,
    minorName: json['minorName'] as String?,
    waiting: json['waiting'] as int,
  );

  final String id;
  final String? minorId;
  final String? minorName;

  /// Position in the waiting list. 0 with a place.
  final int waiting;
}

class Workshop {
  const Workshop({
    required this.id,
    required this.details,
    required this.host,
    required this.hostId,
    this.mine = false,
    this.open = true,
    this.free = 0,
    this.waiting = 0,
    this.minorsNow = false,
    this.status = Review.published,
    this.answer,
    this.version = 1,
    this.seats = const [],
  });

  factory Workshop.fromJson(Map<String, dynamic> json) => Workshop(
    id: json['id'] as String,
    details: WorkshopDetails.fromJson(json),
    host: json['host'] as String,
    hostId: json['hostId'] as String,
    mine: json['mine'] == true,
    open: json['open'] == true,
    free: json['free'] as int,
    waiting: json['waiting'] as int,
    minorsNow: json['minorsNow'] == true,
    status: Review.of(json['status']),
    answer: json['answer'] as String?,
    version: json['version'] as int,
    seats: _all(json['seats'], Seat.fromJson),
  );

  final String id;
  final WorkshopDetails details;
  final String host;
  final String hostId;
  final bool mine;
  final bool open;
  final int free;
  final int waiting;

  /// Minors may sign up today.
  final bool minorsNow;
  final Review status;
  final String? answer;
  final int version;

  /// Of the reader and of the minors they represent.
  final List<Seat> seats;

  String get places => switch ((free, waiting)) {
    (1, _) => 'Queda 1 cupo',
    (> 1, _) => 'Quedan $free cupos',
    (_, 0) => 'No quedan cupos',
    (_, 1) => 'No quedan cupos. 1 persona en lista de espera',
    _ => 'No quedan cupos. $waiting personas en lista de espera',
  };
}

class Mentor {
  const Mentor({
    required this.id,
    required this.name,
    required this.areas,
    required this.about,
    this.free = 0,
    this.minors = false,
  });

  factory Mentor.fromJson(Map<String, dynamic> json) => Mentor(
    id: json['id'] as String,
    name: json['name'] as String,
    areas: Area.fromCodes(json['areas']),
    about: json['about'] as String,
    free: json['free'] as int,
    minors: json['minors'] == true,
  );

  final String id;
  final String name;
  final Set<Area> areas;
  final String about;
  final int free;
  final bool minors;
}

/// What a person writes to become a mentor.
typedef MentorDraft = ({
  Set<Area> areas,
  String about,
  int places,
  bool minors,
});

class MentorOffer {
  const MentorOffer({required this.draft, required this.status, this.answer});

  factory MentorOffer.fromJson(Map<String, dynamic> json) => MentorOffer(
    draft: (
      areas: Area.fromCodes(json['areas']),
      about: json['about'] as String,
      places: json['places'] as int,
      minors: json['minors'] == true,
    ),
    status: Review.of(json['status']),
    answer: json['answer'] as String?,
  );

  final MentorDraft draft;
  final Review status;
  final String? answer;
}

/// With the same topic and time it is accepted. With others, they are proposed.
typedef Terms = ({String topic, int weeks, bool sharesPhone});

class Mentoring {
  const Mentoring({
    required this.id,
    required this.guiding,
    required this.other,
    required this.otherId,
    required this.topic,
    required this.weeks,
    required this.status,
    this.minor = false,
    this.minorName,
    this.endsOn,
    this.paused = false,
    this.phone,
    this.version = 1,
  });

  factory Mentoring.fromJson(Map<String, dynamic> json) => Mentoring(
    id: json['id'] as String,
    guiding: json['guiding'] == true,
    other: json['other'] as String,
    otherId: json['otherId'] as String,
    minor: json['minor'] == true,
    minorName: json['minorName'] as String?,
    topic: json['topic'] as String,
    weeks: json['weeks'] as int,
    status: MentoringState.of(json['status']),
    endsOn: _day(json['endsOn']),
    paused: json['paused'] == true,
    phone: json['phone'] as String?,
    version: json['version'] as int,
  );

  final String id;

  /// The reader is the mentor.
  final bool guiding;
  final String other;
  final String otherId;
  final bool minor;
  final String? minorName;
  final String topic;
  final int weeks;
  final MentoringState status;
  final DateTime? endsOn;

  /// The mentor may not be with minors today.
  final bool paused;
  final String? phone;
  final int version;

  bool get active => status == MentoringState.active;

  bool get open =>
      active ||
      status == MentoringState.asked ||
      status == MentoringState.proposed;

  /// It waits for the reader.
  bool get answers =>
      status == (guiding ? MentoringState.asked : MentoringState.proposed);
}

DateTime? _day(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

class Learning {
  const Learning({
    this.needsConsent = false,
    this.needsAdult = false,
    this.mayTeachMinors = false,
    this.minors = const [],
    this.workshops = const [],
    this.mentors = const [],
    this.offer,
    this.mentorings = const [],
  });

  factory Learning.fromJson(Map<String, dynamic> json) => Learning(
    needsConsent: json['need'] == 'CONSENT',
    needsAdult: json['need'] == 'ADULT',
    mayTeachMinors: json['mayTeachMinors'] == true,
    minors: _all(
      json['minors'],
      (each) => (id: each['id'] as String, name: each['name'] as String),
    ),
    workshops: _all(json['workshops'], Workshop.fromJson),
    mentors: _all(json['mentors'], Mentor.fromJson),
    offer: switch (json['offer']) {
      final Map<String, dynamic> offer => MentorOffer.fromJson(offer),
      _ => null,
    },
    mentorings: _all(json['mentorings'], Mentoring.fromJson),
  );

  final bool needsConsent;
  final bool needsAdult;
  final bool mayTeachMinors;
  final List<Ward> minors;
  final List<Workshop> workshops;
  final List<Mentor> mentors;
  final MentorOffer? offer;
  final List<Mentoring> mentorings;
}

class Guest {
  const Guest({
    required this.adult,
    this.minor = false,
    this.minorName,
    this.waiting = false,
  });

  factory Guest.fromJson(Map<String, dynamic> json) => Guest(
    adult: json['adult'] as String,
    minor: json['minor'] == true,
    minorName: json['minorName'] as String?,
    waiting: json['waiting'] == true,
  );

  final String adult;
  final bool minor;
  final String? minorName;
  final bool waiting;

  String get label =>
      '${minor ? '${minorName ?? 'Menor de edad'}, con $adult' : adult}'
      '${waiting ? ' (en espera)' : ''}';
}

/// A workshop or a mentor, as the office reads it.
class Proposal {
  const Proposal({
    required this.id,
    required this.name,
    required this.about,
    required this.minors,
    required this.waiting,
    required this.own,
    required this.version,
    this.workshop,
    this.host,
    this.signedUp = 0,
    this.areas = const {},
    this.places = 0,
  });

  factory Proposal.workshop(Map<String, dynamic> json) => Proposal(
    id: json['id'] as String,
    name: json['title'] as String,
    about: json['about'] as String,
    minors: json['minors'] == true,
    waiting: json['status'] == Review.waiting.code,
    own: json['own'] == true,
    version: json['version'] as int,
    workshop: WorkshopDetails.fromJson(json),
    host: json['host'] as String,
    signedUp: json['signedUp'] as int,
  );

  factory Proposal.mentor(Map<String, dynamic> json) => Proposal(
    id: json['id'] as String,
    name: json['name'] as String,
    about: json['about'] as String,
    minors: json['minors'] == true,
    waiting: json['status'] == Review.waiting.code,
    own: json['own'] == true,
    version: json['version'] as int,
    areas: Area.fromCodes(json['areas']),
    places: json['places'] as int,
  );

  final String id;
  final String name;
  final String about;
  final bool minors;
  final bool waiting;

  /// It is of who reads it, so another person decides.
  final bool own;
  final int version;

  /// Null for a mentor.
  final WorkshopDetails? workshop;
  final String? host;
  final int signedUp;
  final Set<Area> areas;
  final int places;
}

typedef WatchedMentoring = ({
  String id,
  String mentor,
  String person,
  bool minor,
  String topic,
  DateTime? endsOn,
  bool paused,
  bool own,
});

class LearningBoard {
  const LearningBoard({this.proposals = const [], this.mentorings = const []});

  factory LearningBoard.fromJson(Map<String, dynamic> json) => LearningBoard(
    proposals: [
      ..._all(json['workshops'], Proposal.workshop),
      ..._all(json['mentors'], Proposal.mentor),
    ],
    mentorings: _all(
      json['mentorings'],
      (each) => (
        id: each['id'] as String,
        mentor: each['mentor'] as String,
        person: each['person'] as String,
        minor: each['minor'] == true,
        topic: each['topic'] as String,
        endsOn: _day(each['endsOn']),
        paused: each['paused'] == true,
        own: each['own'] == true,
      ),
    ),
  );

  final List<Proposal> proposals;
  final List<WatchedMentoring> mentorings;
}
