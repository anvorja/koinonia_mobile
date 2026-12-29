enum Need {
  food('FOOD', 'Comida o agua'),
  lodging('LODGING', 'Dónde dormir'),
  transport('TRANSPORT', 'Transporte a otro lugar'),
  medicines('MEDICINES', 'Medicinas'),
  clothes('CLOTHES', 'Ropa o cobijas'),
  company('COMPANY', 'Compañía u oración'),
  other('OTHER', 'Otra cosa');

  const Need(this.code, this.label);

  final String code;
  final String label;

  static Set<Need> fromCodes(Object? codes) => {
    for (final each in values)
      if ((codes! as List<dynamic>).contains(each.code)) each,
  };

  static String describe(Set<Need> some) =>
      some.map((each) => each.label).join('; ');
}

enum Aid {
  lodging('LODGING', 'Hospedaje en mi casa', 'Hospedaje'),
  car('CAR', 'Mi carro', 'Carro'),
  food('FOOD', 'Preparar o llevar comida', 'Comida'),
  hands('HANDS', 'Mis manos: cargar, limpiar, organizar', 'Manos');

  const Aid(this.code, this.label, this.short);

  final String code;
  final String label;

  /// For those who read what someone else offers.
  final String short;

  static Set<Aid> fromCodes(Object? codes) => {
    for (final each in values)
      if ((codes! as List<dynamic>).contains(each.code)) each,
  };

  static String describe(Set<Aid> some) =>
      some.map((each) => each.short).join('; ');
}

String countPeople(int people) =>
    people == 1 ? '1 persona' : '$people personas';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

class Bulletin {
  const Bulletin({
    required this.id,
    required this.text,
    required this.at,
    this.source,
    this.link,
  });

  factory Bulletin.fromJson(Map<String, dynamic> json) => Bulletin(
    id: json['id'] as String,
    text: json['text'] as String,
    at: DateTime.parse(json['at'] as String),
    source: json['source'] as String?,
    link: json['link'] as String?,
  );

  static List<Bulletin> all(Object? json) => [
    for (final each in json! as List<dynamic>)
      Bulletin.fromJson(each as Map<String, dynamic>),
  ];

  final String id;
  final String text;
  final DateTime at;

  /// The authority, or null when the church says it.
  final String? source;
  final String? link;
}

class OwnAnswer {
  const OwnAnswer({
    required this.needs,
    required this.people,
    this.place,
    this.note,
    this.helped = false,
  });

  factory OwnAnswer.fromJson(Map<String, dynamic> json) => OwnAnswer(
    needs: Need.fromCodes(json['needs']),
    people: json['people'] as int,
    place: json['place'] as String?,
    note: json['note'] as String?,
    helped: json['helped'] == true,
  );

  /// Empty when they are well.
  final Set<Need> needs;
  final int people;
  final String? place;
  final String? note;
  final bool helped;

  bool get well => needs.isEmpty;
}

typedef OwnOffer = ({Set<Aid> aids, String? details});

class OpenEmergency {
  const OpenEmergency({
    required this.id,
    required this.title,
    required this.zone,
    this.closedZones,
    this.bulletins = const [],
    this.answer,
    this.offer,
    this.coming = false,
  });

  factory OpenEmergency.fromJson(Map<String, dynamic> json) => OpenEmergency(
    id: json['id'] as String,
    title: json['title'] as String,
    zone: json['zone'] as String,
    closedZones: json['closedZones'] as String?,
    bulletins: Bulletin.all(json['bulletins']),
    answer: switch (json['answer']) {
      final Map<String, dynamic> answer => OwnAnswer.fromJson(answer),
      _ => null,
    },
    offer: switch (json['offer']) {
      final Map<String, dynamic> offer => (
        aids: Aid.fromCodes(offer['aids']),
        details: offer['details'] as String?,
      ),
      _ => null,
    },
    coming: json['coming'] == true,
  );

  final String id;
  final String title;
  final String zone;
  final String? closedZones;
  final List<Bulletin> bulletins;
  final OwnAnswer? answer;
  final OwnOffer? offer;

  /// Someone is on the way to this person.
  final bool coming;
}

class CurrentEmergencies {
  const CurrentEmergencies({
    required this.open,
    this.mayOpen = false,
    this.needsConsent = false,
    this.needsAdult = false,
  });

  factory CurrentEmergencies.fromJson(Map<String, dynamic> json) =>
      CurrentEmergencies(
        open: [
          for (final each in json['open'] as List<dynamic>)
            OpenEmergency.fromJson(each as Map<String, dynamic>),
        ],
        mayOpen: json['mayOpen'] == true,
        needsConsent: json['need'] == 'CONSENT',
        needsAdult: json['need'] == 'ADULT',
      );

  final List<OpenEmergency> open;
  final bool mayOpen;
  final bool needsConsent;
  final bool needsAdult;
}

/// Going to help someone. The place is asked for apart: it leaves a trace.
class EmergencyTask {
  const EmergencyTask({
    required this.id,
    required this.emergency,
    required this.zone,
    required this.helpers,
    this.closedZones,
    this.accepted = false,
    this.going = false,
    this.name,
    this.needs = const {},
    this.people,
  });

  factory EmergencyTask.fromJson(Map<String, dynamic> json) => EmergencyTask(
    id: json['id'] as String,
    emergency: json['emergency'] as String,
    zone: json['zone'] as String,
    helpers: (json['helpers'] as List<dynamic>).cast<String>(),
    closedZones: json['closedZones'] as String?,
    accepted: json['accepted'] == true,
    going: json['going'] == true,
    name: json['name'] as String?,
    needs: Need.fromCodes(json['needs']),
    people: json['people'] as int?,
  );

  final String id;
  final String emergency;
  final String zone;
  final List<String> helpers;
  final String? closedZones;

  /// By who reads it.
  final bool accepted;

  /// Everyone accepted. Before that, nobody knows whom it is for.
  final bool going;
  final String? name;
  final Set<Need> needs;
  final int? people;
}

typedef HelpPlace = ({String? place, String? note});

typedef EmergencySummary = ({
  int safe,
  int asked,
  int helped,
  int people,
  int offers,
});

class LedEmergency {
  const LedEmergency({
    required this.id,
    required this.title,
    required this.openedAt,
    required this.version,
    this.closedZones,
    this.closedAt,
    this.summary,
  });

  factory LedEmergency.fromJson(Map<String, dynamic> json) => LedEmergency(
    id: json['id'] as String,
    title: json['title'] as String,
    openedAt: DateTime.parse(json['openedAt'] as String),
    version: json['version'] as int,
    closedZones: json['closedZones'] as String?,
    closedAt: _date(json['closedAt']),
    summary: switch (json['summary']) {
      final Map<String, dynamic> each => (
        safe: each['safe'] as int,
        asked: each['asked'] as int,
        helped: each['helped'] as int,
        people: each['people'] as int,
        offers: each['offers'] as int,
      ),
      _ => null,
    },
  );

  final String id;
  final String title;
  final DateTime openedAt;
  final int version;
  final String? closedZones;
  final DateTime? closedAt;
  final EmergencySummary? summary;

  bool get isOpen => closedAt == null;
}

typedef Helper = ({String id, String name});

List<Helper> _helpers(Object? json) => [
  for (final each in (json! as List<dynamic>).cast<Map<String, dynamic>>())
    (id: each['id'] as String, name: each['name'] as String),
];

typedef Sent = ({
  String id,
  bool going,
  List<({String name, bool accepted})> helpers,
});

class HelpRequest {
  const HelpRequest({
    required this.accountId,
    required this.name,
    required this.needs,
    required this.people,
    required this.at,
    this.place,
    this.note,
    this.helped = false,
    this.sent,
  });

  factory HelpRequest.fromJson(Map<String, dynamic> json) => HelpRequest(
    accountId: json['accountId'] as String,
    name: json['name'] as String,
    needs: Need.fromCodes(json['needs']),
    people: json['people'] as int,
    at: DateTime.parse(json['at'] as String),
    place: json['place'] as String?,
    note: json['note'] as String?,
    helped: json['helped'] == true,
    sent: switch (json['sent']) {
      final Map<String, dynamic> sent => (
        id: sent['id'] as String,
        going: sent['going'] == true,
        helpers: [
          for (final each
              in (sent['helpers'] as List<dynamic>)
                  .cast<Map<String, dynamic>>())
            (name: each['name'] as String, accepted: each['accepted'] == true),
        ],
      ),
      _ => null,
    },
  );

  final String accountId;
  final String name;
  final Set<Need> needs;
  final int people;
  final DateTime at;
  final String? place;
  final String? note;
  final bool helped;
  final Sent? sent;
}

typedef Offered = ({String id, String name, Set<Aid> aids, String? details});

/// What the ones who lead see.
class EmergencyBoard {
  const EmergencyBoard({
    required this.emergency,
    required this.well,
    required this.people,
    this.bulletins = const [],
    this.requests = const [],
    this.offers = const [],
    this.helpers = const [],
    this.team = const [],
    this.trusted = const [],
    this.pastor = false,
  });

  factory EmergencyBoard.fromJson(Map<String, dynamic> json) => EmergencyBoard(
    emergency: LedEmergency.fromJson(json['emergency'] as Map<String, dynamic>),
    well: json['well'] as int,
    people: json['people'] as int,
    bulletins: Bulletin.all(json['bulletins']),
    requests: [
      for (final each in json['requests'] as List<dynamic>)
        HelpRequest.fromJson(each as Map<String, dynamic>),
    ],
    offers: [
      for (final each
          in (json['offers'] as List<dynamic>).cast<Map<String, dynamic>>())
        (
          id: each['accountId'] as String,
          name: each['name'] as String,
          aids: Aid.fromCodes(each['aids']),
          details: each['details'] as String?,
        ),
    ],
    helpers: _helpers(json['helpers']),
    team: _helpers(json['team']),
    trusted: _helpers(json['trusted']),
    pastor: json['pastor'] == true,
  );

  final LedEmergency emergency;
  final int well;
  final int people;
  final List<Bulletin> bulletins;
  final List<HelpRequest> requests;
  final List<Offered> offers;

  /// Who may be sent.
  final List<Helper> helpers;
  final List<Helper> team;
  final List<Helper> trusted;

  /// Decides who else sees this.
  final bool pastor;
}

typedef EmergencyDraft = ({
  String title,
  String zone,
  String closedZones,
  String message,
});

typedef BulletinDraft = ({
  String text,
  bool official,
  String source,
  String link,
  bool tellAll,
});
