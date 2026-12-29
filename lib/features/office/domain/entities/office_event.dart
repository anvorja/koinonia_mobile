enum EventStatus {
  draft('DRAFT', 'Borrador, nadie más lo ve'),
  published('PUBLISHED', 'Publicado'),
  cancelled('CANCELLED', 'Cancelado');

  const EventStatus(this.code, this.label);

  final String code;
  final String label;
}

/// Everything goes back when saving: what is missing would be erased.
class EventDetails {
  const EventDetails({
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.forCommunity,
    required this.signUp,
    this.description,
    this.place,
    this.capacity,
  });

  final String title;
  final String? description;
  final String? place;

  /// As the server writes them: the hour of the church, without zone.
  final String startsAt;
  final String endsAt;

  /// Only for verified people.
  final bool forCommunity;
  final bool signUp;

  /// Null when anyone fits.
  final int? capacity;

  DateTime get starts => _instant(startsAt);
  DateTime get ends => _instant(endsAt);

  static DateTime _instant(String local) => DateTime.parse('$local-05:00');
}

/// An event of the agenda, for who edits it.
class OfficeEvent {
  const OfficeEvent({
    required this.id,
    required this.details,
    required this.status,
    required this.signedUp,
    required this.version,
  });

  factory OfficeEvent.fromJson(Map<String, dynamic> json) => OfficeEvent(
    id: json['id'] as String,
    details: EventDetails(
      title: json['title'] as String,
      description: json['description'] as String?,
      place: json['place'] as String?,
      startsAt: json['startsAt'] as String,
      endsAt: json['endsAt'] as String,
      forCommunity: json['audience'] == 'COMMUNITY',
      signUp: json['signUp'] as bool,
      capacity: json['capacity'] as int?,
    ),
    status: EventStatus.values.firstWhere(
      (each) => each.code == json['status'],
    ),
    signedUp: json['signedUp'] as int,
    version: json['version'] as int,
  );

  final String id;
  final EventDetails details;
  final EventStatus status;

  /// How many people.
  final int signedUp;
  final int version;

  /// A draft may keep an old date: it still has to be corrected.
  bool get ended =>
      status != EventStatus.draft && !details.ends.isAfter(DateTime.now());
}
