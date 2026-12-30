/// What is missing before asking.
enum AssistantNeed { closed, consent }

enum AnswerKind { answered, unknown, danger, advice }

class Assistant {
  const Assistant({
    this.need,
    this.title = '',
    this.company = '',
    this.pausedUntil,
    this.requests = const [],
  });

  factory Assistant.fromJson(Map<String, dynamic> json) => Assistant(
    need: switch (json['need']) {
      null => null,
      'CONSENT' => AssistantNeed.consent,
      _ => AssistantNeed.closed,
    },
    title: json['title'] as String,
    company: json['company'] as String,
    pausedUntil: switch (json['pausedUntil']) {
      final String until => DateTime.parse(until),
      _ => null,
    },
    requests: [
      for (final each in json['requests'] as List<dynamic>)
        SentQuestion.fromJson(each as Map<String, dynamic>),
    ],
  );

  /// Null when the person may ask.
  final AssistantNeed? need;

  /// The model that answers now, and the company that runs it.
  final String title;
  final String company;

  /// Null when this person may ask now.
  final DateTime? pausedUntil;
  final List<SentQuestion> requests;
}

/// A question that a person of the church answers.
class SentQuestion {
  const SentQuestion({
    required this.id,
    required this.text,
    this.answer,
    this.name,
    this.version = 1,
  });

  factory SentQuestion.fromJson(Map<String, dynamic> json) => SentQuestion(
    id: json['id'] as String,
    text: json['text'] as String,
    answer: json['answer'] as String?,
    name: json['name'] as String?,
    version: json['version'] as int? ?? 1,
  );

  final String id;
  final String text;

  /// Null while nobody has answered.
  final String? answer;

  /// Who asked. Only the office knows it.
  final String? name;
  final int version;
}

class Answer {
  const Answer(this.kind, this.text, [this.source]);

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
    switch (json['kind']) {
      'DANGER' => AnswerKind.danger,
      'UNKNOWN' => AnswerKind.unknown,
      'ADVICE' => AnswerKind.advice,
      _ => AnswerKind.answered,
    },
    json['text'] as String,
    json['source'] as String?,
  );

  final AnswerKind kind;
  final String text;

  /// Where the church says it.
  final String? source;
}
