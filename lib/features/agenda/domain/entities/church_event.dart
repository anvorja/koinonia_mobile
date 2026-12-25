class ChurchEvent {
  const ChurchEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    this.description,
    this.place,
    this.communityOnly = false,
    this.cancelled = false,
  });

  factory ChurchEvent.fromJson(Map<String, dynamic> json) => ChurchEvent(
    id: json['id'] as String,
    title: json['title'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    description: json['description'] as String?,
    place: json['place'] as String?,
    communityOnly: json['audience'] == 'COMMUNITY',
    cancelled: json['cancelled'] == true,
  );

  final String id;
  final String title;
  final DateTime startsAt;
  final String? description;
  final String? place;
  final bool communityOnly;
  final bool cancelled;
}
