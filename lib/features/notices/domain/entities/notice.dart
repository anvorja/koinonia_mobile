/// The server writes the words, so a new kind can be read before this app
/// knows it.
class Notice {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    required this.sentAt,
    required this.read,
  });

  factory Notice.fromJson(Map<String, dynamic> json) => Notice(
    id: json['id'] as String,
    kind: json['kind'] as String,
    title: json['title'] as String,
    text: json['text'] as String,
    sentAt: DateTime.parse(json['createdAt'] as String),
    read: json['read'] as bool,
  );

  final String id;
  final String kind;
  final String title;
  final String text;
  final DateTime sentAt;
  final bool read;
}

class Inbox {
  const Inbox({required this.unread, required this.notices});

  factory Inbox.fromJson(Map<String, dynamic> json) => Inbox(
    unread: json['unread'] as int,
    notices: [
      for (final item in json['notices'] as List<dynamic>)
        Notice.fromJson(item as Map<String, dynamic>),
    ],
  );

  static const empty = Inbox(unread: 0, notices: []);

  final int unread;

  /// The newest first.
  final List<Notice> notices;
}
