import 'dart:math';

class Place {
  const Place(this.latitude, this.longitude);

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    (json['latitude'] as num).toDouble(),
    (json['longitude'] as num).toDouble(),
  );

  final double latitude;
  final double longitude;

  Map<String, Object?> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// How near someone lives. The exact distance is never said.
enum Closeness {
  steps(
    'STEPS',
    100,
    'Mi cuadra',
    'A unos pasos: tu cuadra, edificio o unidad',
  ),
  halfKm('HALF_KM', 500, '500 m', 'A menos de 500 metros'),
  oneKm('ONE_KM', 1000, '1 km', 'A menos de 1 km'),
  twoKm('TWO_KM', 2000, '2 km', 'A menos de 2 km'),
  fiveKm('FIVE_KM', 5000, '5 km', 'A menos de 5 km');

  const Closeness(this.code, this.meters, this.label, this.title);

  factory Closeness.of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => fiveKm);

  final String code;
  final int meters;
  final String label;
  final String title;

  /// For who looks from any place: there is no block of their own.
  String get distance => this == steps ? '100 m' : label;

  double zoomFor(double side, double latitude) =>
      zoomAround(meters, side, latitude);
}

/// The zoom that shows all this distance around a place, in a map whose
/// shortest side has [side] pixels.
double zoomAround(num meters, double side, double latitude) {
  const metersPerPixel = 78271.517;
  final room = max(side - 48, 1);
  final width = metersPerPixel * cos(latitude * pi / 180) * room;
  return min(17, log(width / (2 * meters)) / ln2);
}

const _metersPerDegree = 111195;

double _narrowing(double latitude) => cos(latitude * pi / 180);

/// In a straight line. Within a city, the curve of the earth changes nothing.
double metersBetween(Place one, Place other) {
  final north = other.latitude - one.latitude;
  final east =
      (other.longitude - one.longitude) *
      _narrowing((one.latitude + other.latitude) / 2);
  return _metersPerDegree * sqrt(north * north + east * east);
}

/// The edge of everything at this distance, as a closed line.
List<Place> ringAround(Place center, num meters) {
  const steps = 72;
  final tall = meters / _metersPerDegree;
  final wide = tall / _narrowing(center.latitude);
  return [
    for (var step = 0; step <= steps; step++)
      if (2 * pi * (step % steps) / steps case final angle)
        Place(
          center.latitude + tall * sin(angle),
          center.longitude + wide * cos(angle),
        ),
  ];
}

/// Those at this distance or less, from near to far.
List<Neighbour> nearTo(List<Neighbour> people, Place center, num meters) {
  final away = {
    for (final each in people) each: metersBetween(center, each.point),
  };
  return [
    for (final each in people)
      if (away[each]! <= meters) each,
  ]..sort((one, other) => away[one]!.compareTo(away[other]!));
}

/// What someone still has to do before searching.
enum NearbyNeed { verification, consent, home, appear, profile }

class OwnNearby {
  const OwnNearby({this.need, this.home});

  factory OwnNearby.fromJson(Map<String, dynamic> json) => OwnNearby(
    need: switch (json['need']) {
      null => null,
      'CONSENT' => NearbyNeed.consent,
      'HOME' => NearbyNeed.home,
      'APPEAR' => NearbyNeed.appear,
      'PROFILE' => NearbyNeed.profile,
      _ => NearbyNeed.verification,
    },
    home: switch (json['home']) {
      final Map<String, dynamic> home => Place.fromJson(home),
      _ => null,
    },
  );

  final NearbyNeed? need;

  /// Exact: only its owner receives it.
  final Place? home;
}

class Neighbour {
  const Neighbour({
    required this.accountId,
    required this.name,
    required this.point,
    this.closeness,
    this.neighborhood,
  });

  factory Neighbour.fromJson(Map<String, dynamic> json) => Neighbour(
    accountId: json['accountId'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
    neighborhood: json['neighborhood'] as String?,
    point: Place.fromJson(json['point'] as Map<String, dynamic>),
    closeness: switch (json['closeness']) {
      null => null,
      final code => Closeness.of(code),
    },
  );

  static String _plain(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll(RegExp('[úü]'), 'u');

  /// Their name or their neighborhood has [words], with accents or without.
  bool answersTo(String words) =>
      _plain('$name\n${neighborhood ?? ''}').contains(_plain(words));

  final String accountId;
  final String name;

  /// Null when the person does not show it.
  final String? neighborhood;

  /// It stands for the home of the person, which is somewhere else. People of
  /// the same building share it.
  final Place point;

  /// Null for who looks without a home of their own on the map.
  final Closeness? closeness;
}

/// The middle of all of them, and how far the last one is from it.
({Place center, double meters}) around(List<Neighbour> people) {
  final latitudes = [for (final each in people) each.point.latitude];
  final longitudes = [for (final each in people) each.point.longitude];
  final (south, north) = (latitudes.reduce(min), latitudes.reduce(max));
  final (west, east) = (longitudes.reduce(min), longitudes.reduce(max));
  final center = Place((south + north) / 2, (west + east) / 2);
  const degree = 111320;
  final across = (east - west) * cos(center.latitude * pi / 180);
  return (
    center: center,
    meters: max(300, max(north - south, across) / 2 * degree),
  );
}

class Neighbours {
  const Neighbours({this.found = const [], this.more = false});

  factory Neighbours.fromJson(Map<String, dynamic> json) => Neighbours(
    found: [
      for (final item in (json['found'] ?? json['people']) as List<dynamic>)
        Neighbour.fromJson(item as Map<String, dynamic>),
    ],
    more: json['more'] == true,
  );

  final List<Neighbour> found;

  /// There are people that the server did not send.
  final bool more;
}
