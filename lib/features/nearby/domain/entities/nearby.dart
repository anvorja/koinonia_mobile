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

  /// The zoom that shows all this distance around a home, in a map whose
  /// shortest side has [side] pixels.
  double zoomFor(double side, double latitude) {
    const metersPerPixel = 78271.517;
    final room = max(side - 48, 1);
    final width = metersPerPixel * cos(latitude * pi / 180) * room;
    return min(17, log(width / (2 * meters)) / ln2);
  }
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
    required this.closeness,
    this.neighborhood,
  });

  factory Neighbour.fromJson(Map<String, dynamic> json) => Neighbour(
    accountId: json['accountId'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
    neighborhood: json['neighborhood'] as String?,
    point: Place.fromJson(json['point'] as Map<String, dynamic>),
    closeness: Closeness.of(json['closeness']),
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
  final Closeness closeness;
}

class Neighbours {
  const Neighbours({this.found = const [], this.more = false});

  factory Neighbours.fromJson(Map<String, dynamic> json) => Neighbours(
    found: [
      for (final item in json['found'] as List<dynamic>)
        Neighbour.fromJson(item as Map<String, dynamic>),
    ],
    more: json['more'] == true,
  );

  final List<Neighbour> found;

  /// There are people that the server did not send.
  final bool more;
}
