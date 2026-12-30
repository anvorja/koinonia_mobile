enum GroupDay {
  monday('MONDAY', 'Lunes'),
  tuesday('TUESDAY', 'Martes'),
  wednesday('WEDNESDAY', 'Miércoles'),
  thursday('THURSDAY', 'Jueves'),
  friday('FRIDAY', 'Viernes'),
  saturday('SATURDAY', 'Sábado'),
  sunday('SUNDAY', 'Domingo');

  const GroupDay(this.code, this.label);

  final String code;
  final String label;
}

/// How often people meet, or how often someone lets them.
enum GroupRhythm {
  everyWeek('EVERY_WEEK', 'Cada semana'),
  twiceAMonth('TWICE_A_MONTH', 'Dos veces al mes'),
  onceAMonth('ONCE_A_MONTH', 'Una vez al mes'),
  lastWeek('LAST_WEEK', 'La última semana del mes');

  const GroupRhythm(this.code, this.label);

  final String code;
  final String label;

  /// What someone allows in their home.
  String get offered => switch (this) {
    twiceAMonth => 'Hasta dos veces al mes',
    lastWeek => 'Solo la última semana del mes',
    _ => label,
  };

  static GroupRhythm of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull ?? everyWeek;
}

enum MemberStatus {
  asked('ASKED'),
  inside('IN'),
  declined('DECLINED');

  const MemberStatus(this.code);

  final String code;

  static MemberStatus? of(Object? code) =>
      values.where((each) => each.code == code).firstOrNull;
}

enum GroupState {
  proposed('PROPOSED'),
  returned('RETURNED'),
  rejected('REJECTED'),
  official('OFFICIAL');

  const GroupState(this.code);

  final String code;
}

/// What is still missing before proposing or joining.
enum GroupNeed { consent, adult }

/// What the community sees: never the address.
class GroupAbout {
  const GroupAbout({
    required this.name,
    required this.about,
    required this.zone,
    required this.day,
    required this.time,
    this.rhythm = GroupRhythm.everyWeek,
  });

  factory GroupAbout.fromJson(Map<String, dynamic> json) => GroupAbout(
    name: json['name'] as String,
    about: json['about'] as String,
    zone: json['zone'] as String,
    day: GroupDay.values.firstWhere((each) => each.code == json['day']),
    time: json['time'] as String,
    rhythm: GroupRhythm.of(json['rhythm']),
  );

  final String name;
  final String about;
  final String zone;
  final GroupDay day;

  /// HH:mm in the time of the church.
  final String time;
  final GroupRhythm rhythm;
}

class CommunityGroup {
  const CommunityGroup({
    required this.id,
    required this.about,
    required this.spots,
    required this.leaders,
    this.status,
    this.leading = false,
  });

  factory CommunityGroup.fromJson(Map<String, dynamic> json) => CommunityGroup(
    id: json['id'] as String,
    about: GroupAbout.fromJson(json),
    spots: json['spots'] as int,
    leaders: _names(json['leaders']),
    status: MemberStatus.of(json['status']),
    leading: json['leading'] == true,
  );

  final String id;
  final GroupAbout about;
  final int spots;
  final List<String> leaders;
  final MemberStatus? status;
  final bool leading;
}

class GroupBoard {
  const GroupBoard({required this.groups, this.need});

  factory GroupBoard.fromJson(Map<String, dynamic> json) => GroupBoard(
    groups: [
      for (final item in json['groups'] as List<dynamic>)
        CommunityGroup.fromJson(item as Map<String, dynamic>),
    ],
    need: switch (json['need']) {
      'CONSENT' => GroupNeed.consent,
      'ADULT' => GroupNeed.adult,
      _ => null,
    },
  );

  final List<CommunityGroup> groups;
  final GroupNeed? need;
}

class OwnGroup {
  const OwnGroup({
    required this.id,
    required this.about,
    required this.capacity,
    required this.spots,
    required this.leaders,
    required this.state,
    required this.version,
    this.host,
    this.hostAgreed = false,
    this.place,
    this.note,
    this.status,
    this.leading = false,
    this.hosting = false,
    this.proposed = false,
    this.waiting = 0,
    this.paused = false,
    this.pausedWhy,
    this.chat,
  });

  factory OwnGroup.fromJson(Map<String, dynamic> json) => OwnGroup(
    id: json['id'] as String,
    about: GroupAbout.fromJson(json),
    capacity: json['capacity'] as int,
    spots: json['spots'] as int,
    leaders: _names(json['leaders']),
    state: GroupState.values.firstWhere((each) => each.code == json['state']),
    version: json['version'] as int,
    host: json['host'] as String?,
    hostAgreed: json['hostAgreed'] == true,
    place: json['place'] as String?,
    note: json['note'] as String?,
    status: MemberStatus.of(json['status']),
    leading: json['leading'] == true,
    hosting: json['hosting'] == true,
    proposed: json['proposed'] == true,
    waiting: json['waiting'] as int? ?? 0,
    paused: json['paused'] == true,
    pausedWhy: json['pausedWhy'] as String?,
    chat: json['chat'] as String?,
  );

  final String id;
  final GroupAbout about;
  final int capacity;
  final int spots;
  final List<String> leaders;
  final GroupState state;
  final int version;

  /// Null when nobody offers their home, or this person may not know who.
  final String? host;
  final bool hostAgreed;

  /// Null when nobody wrote it, or this person may not know it.
  final String? place;

  /// What a pastor asks to change, or why it was not approved.
  final String? note;
  final MemberStatus? status;
  final bool leading;
  final bool hosting;
  final bool proposed;

  /// How many people wait for the answer of the leader.
  final int waiting;

  /// The church stopped it for a while.
  final bool paused;

  /// Only for its leader.
  final String? pausedWhy;

  /// WhatsApp group, only for those who are in.
  final String? chat;

  bool get official => state == GroupState.official;
  bool get rejected => state == GroupState.rejected;

  /// Whether this person may see its next meetings.
  bool get meets =>
      official &&
      !paused &&
      (leading || status == MemberStatus.inside || (hosting && hostAgreed));
}

class GroupDraft {
  const GroupDraft({required this.about, required this.capacity});

  final GroupAbout about;
  final int? capacity;

  Map<String, Object?> toJson() => {
    'name': about.name,
    'about': about.about,
    'zone': about.zone,
    'day': about.day.code,
    'time': about.time,
    'rhythm': about.rhythm.code,
    'capacity': capacity,
  };
}

/// Where they meet: at one's own address, or with who has this code.
class GroupHome {
  const GroupHome.own(this.place) : hostCode = '';

  const GroupHome.of(this.hostCode) : place = '';

  final String hostCode;
  final String place;

  Map<String, Object?> toJson() => {'hostCode': hostCode, 'place': place};
}

class GroupMember {
  const GroupMember({
    required this.accountId,
    required this.name,
    required this.code,
    required this.status,
    required this.since,
    this.message,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    accountId: json['accountId'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    status: MemberStatus.of(json['status'])!,
    since: DateTime.parse(json['since'] as String),
    message: json['message'] as String?,
  );

  final String accountId;
  final String name;
  final String code;
  final MemberStatus status;
  final DateTime since;
  final String? message;
}

List<String> _names(Object? json) => [
  for (final name in json! as List<dynamic>) name as String? ?? 'Sin nombre',
];
