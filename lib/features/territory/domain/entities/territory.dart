/// Where the person is counted.
enum KnownArea {
  area('AREA'),
  outside('OUTSIDE'),
  no('NO');

  const KnownArea(this.code);

  final String code;

  static KnownArea of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => no);
}

class OwnArea {
  const OwnArea(this.known, this.name);

  factory OwnArea.fromJson(Map<String, dynamic> json) =>
      OwnArea(KnownArea.of(json['known']), json['name'] as String?);

  final KnownArea known;
  final String? name;
}

/// The wish of a group near home, and where it counts.
class GroupInterest {
  const GroupInterest({
    this.since,
    this.area,
    this.near = false,
    this.stepFree = false,
  });

  /// Null while the person waits for none.
  final DateTime? since;
  final OwnArea? area;

  /// What the place has to be like. Nobody asks why.
  final bool near;
  final bool stepFree;
}

enum CoverageState {
  needsGroup('NEEDS_GROUP'),
  covered('COVERED'),
  few('FEW');

  const CoverageState(this.code);

  final String code;

  static CoverageState of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => few);
}

class Coverage {
  const Coverage({
    required this.name,
    required this.comuna,
    required this.interested,
    required this.groups,
    required this.free,
    required this.near,
    required this.state,
  });

  factory Coverage.fromJson(Map<String, dynamic> json) => Coverage(
    name: json['name'] as String,
    comuna: json['comuna'] as String?,
    interested: json['interested'] as int?,
    groups: json['groups'] as int,
    free: json['free'] as int,
    near: json['near'] as int,
    state: CoverageState.of(json['state']),
  );

  final String name;
  final String? comuna;

  /// Null when they are few: with the number, someone could tell who they are.
  final int? interested;
  final int groups;
  final int free;

  /// Places in the areas that touch it.
  final int near;
  final CoverageState state;
}

class TerritorialSummary {
  const TerritorialSummary({
    required this.at,
    required this.source,
    required this.needed,
    required this.wholeCity,
    required this.sectors,
    required this.ownAreas,
    required this.interested,
    required this.areas,
    required this.unknown,
    required this.outside,
    required this.unplaced,
  });

  factory TerritorialSummary.fromJson(Map<String, dynamic> json) =>
      TerritorialSummary(
        at: DateTime.parse(json['at'] as String),
        source: json['source'] as String,
        needed: json['needed'] as int,
        wholeCity: json['wholeCity'] as bool,
        sectors: [...(json['sectors'] as List<dynamic>).cast<String>()],
        ownAreas: json['ownAreas'] as int?,
        interested: json['interested'] as int?,
        areas: [
          for (final item in json['areas'] as List<dynamic>)
            Coverage.fromJson(item as Map<String, dynamic>),
        ],
        unknown: json['unknown'] as int?,
        outside: json['outside'] as int?,
        unplaced: (json['unplaced'] as List<dynamic>?)?.cast<String>(),
      );

  final DateTime at;
  final String source;

  /// How many people make a new group worth it.
  final int needed;
  final bool wholeCity;
  final List<String> sectors;

  /// Null for who sees the whole city.
  final int? ownAreas;
  final int? interested;
  final List<Coverage> areas;
  final int? unknown;
  final int? outside;

  /// Groups whose area is not in the map; null for who only sees a sector.
  final List<String>? unplaced;
}

class Comuna {
  const Comuna({
    required this.code,
    required this.people,
    required this.groups,
    required this.free,
  });

  factory Comuna.fromJson(Map<String, dynamic> json) => Comuna(
    code: json['code'] as String?,
    people: json['people'] as int?,
    groups: json['groups'] as int,
    free: json['free'] as int,
  );

  /// Null for the countryside.
  final String? code;

  /// Null when they are few.
  final int? people;
  final int groups;
  final int free;

  String get name => switch (code) {
    null => 'Zona rural',
    final code => 'Comuna ${int.parse(code)}',
  };
}

/// How the community is spread over the city. Only numbers.
class Distribution {
  const Distribution({
    required this.at,
    required this.source,
    required this.minimum,
    required this.total,
    required this.comunas,
    required this.outside,
  });

  factory Distribution.fromJson(Map<String, dynamic> json) => Distribution(
    at: DateTime.parse(json['at'] as String),
    source: json['source'] as String,
    minimum: json['minimum'] as int,
    total: json['total'] as int?,
    comunas: [
      for (final item in json['comunas'] as List<dynamic>)
        Comuna.fromJson(item as Map<String, dynamic>),
    ],
    outside: json['outside'] as int?,
  );

  final DateTime at;
  final String source;

  /// With fewer people, the number is hidden.
  final int minimum;

  /// Null when it would give a hidden number away.
  final int? total;
  final List<Comuna> comunas;
  final int? outside;
}
