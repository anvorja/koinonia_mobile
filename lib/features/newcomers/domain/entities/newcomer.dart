enum Channel {
  whatsApp('WHATSAPP', 'WhatsApp'),
  call('CALL', 'Llamada'),
  inPerson('IN_PERSON', 'En persona, en la iglesia');

  const Channel(this.code, this.label);

  factory Channel.of(Object? code) =>
      values.firstWhere((each) => each.code == code, orElse: () => inPerson);

  final String code;
  final String label;
}

/// Ideas that the person chooses. Nobody marks progress.
enum Interest {
  know('KNOW', 'Conocer la iglesia'),
  company('COMPANY', 'Tener compañía'),
  learn('LEARN', 'Aprender más de la fe'),
  takePart('TAKE_PART', 'Participar en grupos o servir');

  const Interest(this.code, this.label);

  static Set<Interest> fromCodes(List<dynamic> codes) => {
    for (final each in values)
      if (codes.contains(each.code)) each,
  };

  final String code;
  final String label;
}

/// How to reach someone new, and what they would like.
class Reach {
  const Reach({required this.channel, this.phone, this.interests = const {}});

  factory Reach.fromJson(Map<String, dynamic> json) => Reach(
    channel: Channel.of(json['channel']),
    phone: json['phone'] as String?,
    interests: Interest.fromCodes(json['interests'] as List<dynamic>),
  );

  final Channel channel;
  final String? phone;
  final Set<Interest> interests;

  String get wishes => interests.map((each) => each.label).join(', ');
}

/// What this person asked for.
class Company {
  const Company({
    required this.reach,
    required this.waiting,
    this.message,
    this.companion,
    this.nextStep,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    reach: Reach.fromJson(json),
    waiting: json['waiting'] == true,
    message: json['message'] as String?,
    companion: json['companion'] as String?,
    nextStep: json['nextStep'] as String?,
  );

  final Reach reach;

  /// Nobody accompanies them yet.
  final bool waiting;
  final String? message;
  final String? companion;
  final String? nextStep;
}

class Newcomer {
  const Newcomer({
    required this.id,
    required this.name,
    required this.reach,
    required this.guest,
    required this.mine,
    required this.waiting,
    required this.createdAt,
    required this.version,
    this.companion,
    this.message,
    this.nextStep,
    this.contactedAt,
  });

  factory Newcomer.fromJson(Map<String, dynamic> json) => Newcomer(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Sin nombre',
    reach: Reach.fromJson(json),
    guest: json['guest'] == true,
    mine: json['mine'] == true,
    waiting: json['waiting'] == true,
    createdAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
    companion: json['companion'] as String?,
    message: json['message'] as String?,
    nextStep: json['nextStep'] as String?,
    contactedAt: switch (json['contactedAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
  );

  final String id;
  final String name;
  final Reach reach;

  /// A visitor without the application.
  final bool guest;

  /// The reader accompanies them. Only then the phone and the texts come.
  final bool mine;
  final bool waiting;
  final DateTime createdAt;
  final int version;
  final String? companion;
  final String? message;
  final String? nextStep;
  final DateTime? contactedAt;
}

typedef Companion = ({String id, String name});

class NewcomerDesk {
  const NewcomerDesk({required this.people, required this.team});

  factory NewcomerDesk.fromJson(Map<String, dynamic> json) => NewcomerDesk(
    people: [
      for (final item in json['cases'] as List<dynamic>)
        Newcomer.fromJson(item as Map<String, dynamic>),
    ],
    team: [
      for (final item
          in (json['team'] as List<dynamic>).cast<Map<String, dynamic>>())
        (
          id: item['id'] as String,
          name: item['name'] as String? ?? 'Sin nombre',
        ),
    ],
  );

  final List<Newcomer> people;

  /// Whom the reader may choose; empty when they do not.
  final List<Companion> team;
}
