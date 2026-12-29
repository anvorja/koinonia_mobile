/// A subject that may be kept off the phones. The server writes the words.
class NoticeChoice {
  const NoticeChoice({
    required this.topic,
    required this.title,
    required this.text,
    required this.office,
    required this.on,
  });

  factory NoticeChoice.fromJson(Map<String, dynamic> json) => NoticeChoice(
    topic: json['topic'] as String,
    title: json['title'] as String,
    text: json['text'] as String,
    office: json['office'] as bool,
    on: json['on'] as bool,
  );

  final String topic;
  final String title;
  final String text;

  /// Only for who has a role in the office.
  final bool office;
  final bool on;
}
