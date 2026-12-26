/// What a person is to another one. The order is the one of the list.
enum TieKind {
  spouse('SPOUSE', 'Cónyuge'),
  parent('PARENT', 'Padre o madre'),
  child('CHILD', 'Hijo o hija'),
  adoptiveParent('ADOPTIVE_PARENT', 'Padre o madre por adopción'),
  adoptiveChild('ADOPTIVE_CHILD', 'Hijo o hija por adopción'),
  stepParent('STEP_PARENT', 'Padrastro o madrastra'),
  stepChild('STEP_CHILD', 'Hijastro o hijastra'),
  sibling('SIBLING', 'Hermano o hermana'),
  halfSibling('HALF_SIBLING', 'Medio hermano o media hermana'),
  stepSibling('STEP_SIBLING', 'Hermanastro o hermanastra'),
  grandparent('GRANDPARENT', 'Abuelo o abuela'),
  grandchild('GRANDCHILD', 'Nieto o nieta'),
  guardian('GUARDIAN', 'Tutor o tutora legal'),
  ward('WARD', 'A mi cargo por tutela'),
  caregiver('CAREGIVER', 'Quien me cuida'),
  caredFor('CARED_FOR', 'A quien cuido'),
  other('OTHER', 'Otro familiar');

  const TieKind(this.code, this.label);

  factory TieKind.of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => other);

  final String code;
  final String label;

  /// What an adult can be to the minor they represent, as they say it.
  static const ofMinor = {
    parent: 'Padre o madre',
    adoptiveParent: 'Padre o madre por adopción',
    stepParent: 'Padrastro o madrastra',
    grandparent: 'Abuelo o abuela',
    sibling: 'Hermano o hermana mayor',
    guardian: 'Tutor o tutora legal',
    caregiver: 'Persona que lo cuida',
    other: 'Otro familiar',
  };
}

/// What someone still has to do before taking part.
enum FamilyNeed { verification, consent, adult }

class Relative {
  const Relative({
    required this.id,
    required this.name,
    required this.kind,
    required this.confirmed,
    required this.sent,
  });

  factory Relative.fromJson(Map<String, dynamic> json) => Relative(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    kind: TieKind.of(json['kind']),
    confirmed: json['status'] == 'CONFIRMED',
    sent: json['sent'] == true,
  );

  final String id;
  final String name;

  /// What this person is to the one who looks at it.
  final TieKind kind;
  final bool confirmed;
  final bool sent;

  bool get waitsForMe => !sent && !confirmed;
}

class Resident {
  const Resident({
    required this.id,
    required this.name,
    this.minor = false,
    this.minorId,
    this.active = true,
    this.self = false,
    this.removable = false,
  });

  factory Resident.fromJson(Map<String, dynamic> json) => Resident(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    minor: json['minor'] == true,
    minorId: json['minorId'] as String?,
    active: json['active'] == true,
    self: json['self'] == true,
    removable: json['removable'] == true,
  );

  final String id;
  final String name;
  final bool minor;

  /// Which of the minors that the caller represents this is.
  final String? minorId;

  /// False while the invitation waits.
  final bool active;
  final bool self;
  final bool removable;
}

class Home {
  const Home({required this.name, required this.residents});

  factory Home.fromJson(Map<String, dynamic> json) => Home(
    name: json['name'] as String,
    residents: [
      for (final item in json['residents'] as List<dynamic>)
        Resident.fromJson(item as Map<String, dynamic>),
    ],
  );

  final String name;
  final List<Resident> residents;

  bool get hasOneAdult =>
      residents.where((each) => !each.minor && each.active).length == 1;
}

class HomeInvitation {
  const HomeInvitation({
    required this.id,
    required this.home,
    required this.by,
  });

  factory HomeInvitation.fromJson(Map<String, dynamic> json) => HomeInvitation(
    id: json['id'] as String,
    home: json['home'] as String,
    by: json['by'] as String? ?? 'Alguien',
  );

  final String id;
  final String home;
  final String by;
}

enum MinorStatus { open, confirmed, rejected }

class Minor {
  const Minor({
    required this.id,
    required this.kind,
    required this.status,
    required this.legalName,
    required this.birthDate,
    this.attendingSince,
    this.baptizedOn,
    this.answer,
  });

  factory Minor.fromJson(Map<String, dynamic> json) => Minor(
    id: json['id'] as String,
    kind: TieKind.of(json['kind']),
    status: switch (json['status']) {
      'CONFIRMED' => MinorStatus.confirmed,
      'REJECTED' => MinorStatus.rejected,
      _ => MinorStatus.open,
    },
    legalName: json['legalName'] as String,
    birthDate: DateTime.parse(json['birthDate'] as String),
    attendingSince: _day(json['attendingSince']),
    baptizedOn: _day(json['baptizedOn']),
    answer: json['answer'] as String?,
  );

  static DateTime? _day(Object? text) =>
      text == null ? null : DateTime.parse(text as String);

  final String id;

  /// What the caller is to the minor.
  final TieKind kind;
  final MinorStatus status;
  final String legalName;
  final DateTime birthDate;
  final DateTime? attendingSince;
  final DateTime? baptizedOn;

  /// Why the church could not confirm it.
  final String? answer;
}

class MinorDraft {
  const MinorDraft({
    required this.kind,
    required this.legalName,
    required this.birthDate,
    required this.authorized,
    required this.policyVersion,
  });

  final TieKind kind;
  final String legalName;
  final DateTime birthDate;
  final bool authorized;
  final int policyVersion;

  Map<String, Object?> toJson() => {
    'kind': kind.code,
    'legalName': legalName,
    'birthDate': birthDate.toIso8601String().substring(0, 10),
    'authorized': authorized,
    'policyVersion': policyVersion,
  };
}

class Family {
  const Family({
    this.needs,
    this.relatives = const [],
    this.home,
    this.invitations = const [],
    this.minors = const [],
  });

  factory Family.fromJson(Map<String, dynamic> json) => Family(
    needs: switch (json['needs']) {
      null => null,
      'CONSENT' => FamilyNeed.consent,
      'ADULT' => FamilyNeed.adult,
      _ => FamilyNeed.verification,
    },
    relatives: [
      for (final item in json['relatives'] as List<dynamic>)
        Relative.fromJson(item as Map<String, dynamic>),
    ],
    home: switch (json['home']) {
      final Map<String, dynamic> home => Home.fromJson(home),
      _ => null,
    },
    invitations: [
      for (final item in json['invitations'] as List<dynamic>)
        HomeInvitation.fromJson(item as Map<String, dynamic>),
    ],
    minors: [
      for (final item in json['minors'] as List<dynamic>)
        Minor.fromJson(item as Map<String, dynamic>),
    ],
  );

  final FamilyNeed? needs;
  final List<Relative> relatives;
  final Home? home;
  final List<HomeInvitation> invitations;
  final List<Minor> minors;

  bool get ready => needs == null;

  int get waiting =>
      invitations.length + relatives.where((each) => each.waitsForMe).length;

  /// Confirmed minors who are not in the home yet.
  List<Minor> get awayFromHome => [
    for (final minor in minors)
      if (minor.status == MinorStatus.confirmed &&
          !(home?.residents.any((each) => each.minorId == minor.id) ?? true))
        minor,
  ];
}
