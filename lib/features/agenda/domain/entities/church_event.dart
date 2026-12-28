class ChurchEvent {
  const ChurchEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    this.description,
    this.place,
    this.communityOnly = false,
    this.cancelled = false,
    this.open = false,
    this.spots,
  });

  factory ChurchEvent.fromJson(Map<String, dynamic> json) => ChurchEvent(
    id: json['id'] as String,
    title: json['title'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    description: json['description'] as String?,
    place: json['place'] as String?,
    communityOnly: json['audience'] == 'COMMUNITY',
    cancelled: json['cancelled'] == true,
    open: json['open'] == true,
    spots: json['spots'] as int?,
  );

  final String id;
  final String title;
  final DateTime startsAt;
  final String? description;
  final String? place;
  final bool communityOnly;
  final bool cancelled;

  /// People may sign up now.
  final bool open;

  /// Places left; null when there is no limit.
  final int? spots;
}

/// What this person has to do before signing up.
enum SignUpNeed { name, consent, adult }

class OwnSignUps {
  const OwnSignUps({this.events = const {}, this.need});

  factory OwnSignUps.fromJson(Map<String, dynamic> json) => OwnSignUps(
    events: {...(json['events'] as List<dynamic>).cast<String>()},
    need: switch (json['need']) {
      'NAME' => SignUpNeed.name,
      'CONSENT' => SignUpNeed.consent,
      'ADULT' => SignUpNeed.adult,
      _ => null,
    },
  );

  final Set<String> events;
  final SignUpNeed? need;
}
