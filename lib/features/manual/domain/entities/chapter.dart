/// A part of the user manual, with what it explains.
class Chapter {
  const Chapter({required this.title, required this.topics});

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
    title: json['title'] as String,
    topics: [
      for (final topic in (json['topics'] as List).cast<Map<String, dynamic>>())
        (title: topic['title'] as String, text: topic['text'] as String),
    ],
  );

  final String title;
  final List<({String title, String text})> topics;
}
