/// What the super administrator asked in test mode, one day or one time.
class Trial {
  const Trial({
    required this.id,
    required this.startedAt,
    required this.open,
    required this.totals,
    required this.cost,
    required this.reviewed,
    required this.wrong,
  });

  factory Trial.fromJson(Map<String, dynamic> json) => Trial(
    id: json['id'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    open: json['endedAt'] == null,
    totals: {
      for (final each
          in (json['totals'] as List<dynamic>).cast<Map<String, dynamic>>())
        each['what'] as String: each['amount'] as int,
    },
    cost: (json['cost'] as num).toDouble(),
    reviewed: json['reviewed'] as int,
    wrong: json['wrong'] as int,
  );

  final String id;
  final DateTime startedAt;

  /// Whether the next question still goes here.
  final bool open;
  final Map<String, int> totals;
  final double cost;
  final int reviewed;
  final int wrong;

  int get asked => totals['ASKED'] ?? 0;
}

enum Review { pending, good, wrong }

class TrialTurn {
  const TrialTurn({
    required this.id,
    required this.askedAt,
    required this.question,
    required this.answer,
    required this.counted,
    required this.review,
    this.kind,
    this.source,
    this.company = Duration.zero,
    this.cost = 0,
    this.note,
  });

  factory TrialTurn.fromJson(Map<String, dynamic> json) => TrialTurn(
    id: json['id'] as String,
    askedAt: DateTime.parse(json['askedAt'] as String),
    question: json['question'] as String,
    answer: json['answer'] as String,
    counted: (json['counted'] as List<dynamic>).cast<String>(),
    review: switch (json['review']) {
      'GOOD' => Review.good,
      'WRONG' => Review.wrong,
      _ => Review.pending,
    },
    kind: json['kind'] as String?,
    source: json['source'] as String?,
    company: Duration(milliseconds: json['companyMillis'] as int),
    cost: (json['cost'] as num).toDouble(),
    note: json['note'] as String?,
  );

  static const _endings = {
    'LIMITED': 'Frenada por ser muchas seguidas',
    'COMPANY_FAILED': 'Falló la empresa de la IA',
    'COMPANY_NONE': 'La IA no encontró respuesta',
    'COMPANY': 'Respondida con la IA',
    'REMEMBERED': 'Repetida, sin volver a pagar',
    'KNOWN': 'Respondida sin usar la IA',
    'SMALL_TALK': 'Saludo o conversación, sin usar la IA',
    'ADVICE': 'Enviada a hablar con un pastor',
    'AMBIGUOUS': 'No se entendió',
    'PROMPT_INJECTION': 'Rechazada: intento de manipularlo',
    'PROFANITY': 'Rechazada: grosería u ofensa',
    'SEXUAL_CONTENT': 'Rechazada: contenido sexual',
    'SENSITIVE_INFORMATION': 'Rechazada: datos de personas',
    'MIXED_INTENT': 'Rechazada: mezcla temas',
    'OUT_OF_SCOPE': 'Rechazada: otro tema',
    'POSTPONED': 'La IA no estaba disponible',
  };

  final String id;
  final DateTime askedAt;
  final String question;
  final String answer;
  final List<String> counted;
  final Review review;

  /// Null when it was stopped, and then the answer says why.
  final String? kind;
  final String? source;

  /// How long the company took.
  final Duration company;
  final double cost;

  /// What it should have answered.
  final String? note;

  bool get usedCompany => counted.contains('COMPANY');

  /// The first one that was counted says how it ended.
  String get ending => kind == 'DANGER'
      ? 'Peligro: enviada al 123'
      : _endings.entries
                .where((each) => counted.contains(each.key))
                .firstOrNull
                ?.value ??
            'Respondida';
}

typedef TrialDetail = ({Trial trial, List<TrialTurn> turns});
