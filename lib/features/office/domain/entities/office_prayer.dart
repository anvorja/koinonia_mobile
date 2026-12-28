import '../../../prayer/domain/entities/prayer.dart';

/// One that a pastor must read.
class OfficePrayer {
  const OfficePrayer({
    required this.id,
    required this.audience,
    required this.text,
    required this.sentAt,
    required this.version,
    this.thanks,
    this.author,
    this.anonymous = false,
    this.own = false,
    this.flagged = false,
  });

  factory OfficePrayer.fromJson(Map<String, dynamic> json) => OfficePrayer(
    id: json['id'] as String,
    audience: Audience.values.firstWhere(
      (each) => each.code == json['audience'],
    ),
    text: json['text'] as String,
    thanks: json['thanks'] as String?,
    author: json['author'] as String?,
    anonymous: json['anonymous'] as bool,
    own: json['own'] as bool,
    flagged: json['flagged'] as bool,
    sentAt: DateTime.parse(json['createdAt'] as String),
    version: json['version'] as int,
  );

  final String id;
  final Audience audience;
  final String text;
  final String? thanks;
  final String? author;
  final bool anonymous;

  /// Someone else must read it.
  final bool own;

  /// Others already see it, and someone asked to read it again.
  final bool flagged;
  final DateTime sentAt;
  final int version;
}
