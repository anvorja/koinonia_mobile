enum Audience {
  onlyMe('ONLY_ME', 'Solo yo', 'Nadie más la verá.'),
  pastors(
    'PASTORS',
    'Los pastores',
    'La leen solo los pastores. Te avisamos cuando la lean.',
  ),
  community(
    'COMMUNITY',
    'La comunidad verificada',
    'Un pastor la lee antes de publicarla. Después se ve durante 7 días. Si '
        'hablas de otra persona, no pongas su nombre ni detalles suyos.',
  );

  const Audience(this.code, this.label, this.help);

  final String code;
  final String label;
  final String help;
}

enum PrayerStatus {
  open('OPEN'),
  received('RECEIVED'),
  inReview('IN_REVIEW'),
  returned('RETURNED'),
  published('PUBLISHED'),
  ended('ENDED');

  const PrayerStatus(this.code);

  final String code;
}

/// What the community sees. Without [author], they asked not to be named.
class SharedPrayer {
  const SharedPrayer({
    required this.id,
    required this.text,
    this.thanks,
    this.author,
    this.own = false,
    this.saved = false,
  });

  factory SharedPrayer.fromJson(Map<String, dynamic> json) => SharedPrayer(
    id: json['id'] as String,
    text: json['text'] as String,
    thanks: json['thanks'] as String?,
    author: json['author'] as String?,
    own: json['own'] == true,
    saved: json['saved'] == true,
  );

  final String id;
  final String text;
  final String? thanks;
  final String? author;
  final bool own;
  final bool saved;
}

class PrayerBoard {
  const PrayerBoard({required this.prayers, required this.reminded});

  final List<SharedPrayer> prayers;

  /// Whether this person wants a notice each week.
  final bool reminded;
}

class PrayerDraft {
  const PrayerDraft({
    required this.audience,
    required this.anonymous,
    required this.text,
    this.thanks,
  });

  final Audience audience;
  final bool anonymous;
  final String text;
  final String? thanks;

  Map<String, Object?> toJson() => {
    'audience': audience.code,
    'anonymous': anonymous,
    'text': text,
    'thanks': thanks,
  };
}

class OwnPrayer {
  const OwnPrayer({
    required this.id,
    required this.about,
    required this.status,
    required this.version,
    this.note,
    this.until,
  });

  factory OwnPrayer.fromJson(Map<String, dynamic> json) => OwnPrayer(
    id: json['id'] as String,
    about: PrayerDraft(
      audience: Audience.values.firstWhere(
        (each) => each.code == json['audience'],
      ),
      anonymous: json['anonymous'] == true,
      text: json['text'] as String,
      thanks: json['thanks'] as String?,
    ),
    status: PrayerStatus.values.firstWhere(
      (each) => each.code == json['status'],
    ),
    version: json['version'] as int,
    note: json['note'] as String?,
    until: switch (json['until']) {
      final String until => DateTime.parse(until),
      _ => null,
    },
  );

  final String id;
  final PrayerDraft about;
  final PrayerStatus status;
  final int version;

  /// What a pastor asks to change.
  final String? note;

  /// When the community stops seeing it.
  final DateTime? until;
}
