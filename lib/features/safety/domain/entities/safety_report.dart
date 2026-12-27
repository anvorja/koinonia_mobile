enum ReportCategory {
  harassment('HARASSMENT', 'Acoso o mensajes que no quiero'),
  violence('VIOLENCE', 'Violencia o amenazas'),
  minorAtRisk('MINOR_AT_RISK', 'Un menor de edad en riesgo'),
  fraud('FRAUD', 'Pide dinero o parece una estafa'),
  impersonation('IMPERSONATION', 'Se hace pasar por otra persona'),
  content('CONTENT', 'Contenido ofensivo o inapropiado'),
  other('OTHER', 'Otra cosa');

  const ReportCategory(this.code, this.label);

  final String code;
  final String label;
}

/// Who must not read it, because the person who reports asked for it.
enum Avoid {
  nobody('NOBODY', 'Todo el equipo que atiende denuncias'),
  pastors('PASTORS', 'El equipo, menos los pastores'),
  careTeam('CARE_TEAM', 'El equipo, menos el equipo de protección');

  const Avoid(this.code, this.label);

  final String code;
  final String label;
}

class NewReport {
  const NewReport({
    required this.category,
    required this.description,
    required this.avoid,
    this.person = '',
    this.accountId,
    this.talentId,
  });

  final ReportCategory category;
  final String description;
  final Avoid avoid;

  /// Who it is about, in the words of the person who reports.
  final String person;
  final String? accountId;

  /// One of that person's talents, when that is what worries.
  final String? talentId;
}

/// A report as its author follows it: never the measures.
class SafetyReport {
  const SafetyReport({
    required this.category,
    required this.description,
    required this.status,
    required this.sentAt,
    this.person,
    this.answer,
  });

  factory SafetyReport.fromJson(Map<String, dynamic> json) => SafetyReport(
    category: ReportCategory.values.firstWhere(
      (each) => each.code == json['category'],
      orElse: () => ReportCategory.other,
    ),
    description: json['description'] as String,
    status: switch (json['status']) {
      'RECEIVED' => 'Recibida',
      'CLOSED' => 'Terminada',
      _ => 'En revisión',
    },
    sentAt: DateTime.parse(json['createdAt'] as String),
    person: json['person'] as String?,
    answer: json['answer'] as String?,
  );

  final ReportCategory category;
  final String description;
  final String status;
  final DateTime sentAt;
  final String? person;
  final String? answer;
}

class BlockedPerson {
  const BlockedPerson({required this.accountId, required this.name});

  factory BlockedPerson.fromJson(Map<String, dynamic> json) => BlockedPerson(
    accountId: json['accountId'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
  );

  final String accountId;
  final String name;
}
