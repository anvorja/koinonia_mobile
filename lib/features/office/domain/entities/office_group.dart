import '../../../groups/domain/entities/group.dart';

/// Someone proposed it, and a pastor decides.
class WaitingGroup {
  const WaitingGroup({
    required this.id,
    required this.about,
    required this.capacity,
    required this.hostAgreed,
    required this.own,
    required this.neighbors,
    required this.sentAt,
    required this.version,
    this.proposer,
    this.host,
    this.place,
  });

  factory WaitingGroup.fromJson(Map<String, dynamic> json) => WaitingGroup(
    id: json['id'] as String,
    about: GroupAbout.fromJson(json),
    capacity: json['capacity'] as int,
    proposer: json['proposer'] as String?,
    host: json['host'] as String?,
    hostAgreed: json['hostAgreed'] as bool,
    place: json['place'] as String?,
    own: json['own'] as bool,
    neighbors: [
      for (final item in json['neighbors'] as List<dynamic>)
        if (item case {'name': final String name, 'spots': final int spots})
          (name: name, spots: spots),
    ],
    sentAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
  );

  final String id;
  final GroupAbout about;
  final int capacity;
  final String? proposer;

  /// Null while nobody offers their home.
  final String? host;
  final bool hostAgreed;
  final String? place;

  /// Somebody else has to decide.
  final bool own;

  /// Groups that the church already has in the same neighborhood.
  final List<({String name, int spots})> neighbors;
  final DateTime sentAt;
  final int version;
}

/// A group of the church, without its address nor who is in it.
class OfficialGroup {
  const OfficialGroup({
    required this.id,
    required this.about,
    required this.capacity,
    required this.people,
    required this.leaders,
    required this.paused,
    required this.own,
    required this.version,
    this.pausedWhy,
  });

  factory OfficialGroup.fromJson(Map<String, dynamic> json) => OfficialGroup(
    id: json['id'] as String,
    about: GroupAbout.fromJson({...json, 'about': ''}),
    capacity: json['capacity'] as int,
    people: json['people'] as int,
    leaders: [
      for (final name in json['leaders'] as List<dynamic>)
        name as String? ?? 'Sin nombre',
    ],
    paused: json['paused'] as bool,
    pausedWhy: json['pausedWhy'] as String?,
    own: json['own'] as bool,
    version: json['version'] as int,
  );

  final String id;
  final GroupAbout about;
  final int capacity;
  final int people;
  final List<String> leaders;
  final bool paused;
  final String? pausedWhy;

  /// The reader leads it.
  final bool own;
  final int version;
}

enum GroupRefusal {
  /// It may be sent again.
  change('return'),
  rejection('rejection');

  const GroupRefusal(this.path);

  final String path;
}
