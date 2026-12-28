import '../../../safety/domain/entities/safety_report.dart';

enum ReportStatus {
  received('RECEIVED', 'Recibida'),
  inReview('IN_REVIEW', 'En revisión'),
  closed('CLOSED', 'Terminada');

  const ReportStatus(this.code, this.label);

  final String code;
  final String label;
}

enum ReportOutcome {
  measures('MEASURES', 'Se tomaron medidas'),
  noMeasures('NO_MEASURES', 'No hicieron falta medidas'),
  notEnough('NOT_ENOUGH', 'No hubo información suficiente'),
  referred('REFERRED', 'Se llevó a las autoridades');

  const ReportOutcome(this.code, this.label);

  final String code;
  final String label;
}

class ReportPerson {
  const ReportPerson({
    required this.id,
    required this.name,
    required this.code,
  });

  static ReportPerson? fromJson(Object? json) => switch (json) {
    final Map<String, dynamic> person => ReportPerson(
      id: person['id'] as String,
      name: person['displayName'] as String? ?? 'Sin nombre',
      code: person['code'] as String,
    ),
    _ => null,
  };

  final String id;
  final String name;
  final String code;
}

/// Without what happened: reading it leaves a trace.
class ListedReport {
  const ListedReport({
    required this.id,
    required this.category,
    required this.urgent,
    required this.status,
    required this.sentAt,
    this.account,
    this.responsible,
    this.outcome,
  });

  factory ListedReport.fromJson(Map<String, dynamic> json) => ListedReport(
    id: json['id'] as String,
    category: ReportCategory.values.firstWhere(
      (each) => each.code == json['category'],
      orElse: () => ReportCategory.other,
    ),
    urgent: json['urgent'] as bool,
    status: ReportStatus.values.firstWhere(
      (each) => each.code == json['status'],
      orElse: () => ReportStatus.inReview,
    ),
    sentAt: DateTime.parse(json['createdAt'] as String),
    account: ReportPerson.fromJson(json['account']),
    responsible: json['responsible'] as String?,
    outcome: ReportOutcome.values
        .where((each) => each.code == json['outcome'])
        .firstOrNull,
  );

  final String id;
  final ReportCategory category;
  final bool urgent;
  final ReportStatus status;
  final DateTime sentAt;
  final ReportPerson? account;
  final String? responsible;
  final ReportOutcome? outcome;

  bool get isClosed => status == ReportStatus.closed;
}

/// Something done about a report, already in words.
class ReportStep {
  const ReportStep({required this.label, required this.at, this.note, this.by});

  factory ReportStep.fromJson(Map<String, dynamic> json) => ReportStep(
    label: switch (json['kind']) {
      'TAKEN' => 'Se hizo cargo',
      'NOTE' => 'Nota',
      'LINKED' => 'Indicó la cuenta',
      'UNLINKED' => 'Quitó la cuenta',
      'PROFILE_HIDDEN' => 'Ocultó el perfil',
      'PROFILE_SHOWN' => 'Mostró de nuevo el perfil',
      'CLOSED' => 'La terminó',
      'REOPENED' => 'La abrió de nuevo',
      _ => 'Otro cambio',
    },
    at: DateTime.parse(json['at'] as String),
    note: json['note'] as String?,
    by: json['by'] as String?,
  );

  final String label;
  final DateTime at;
  final String? note;
  final String? by;
}

/// The whole report, for who attends it.
class OfficeReport {
  const OfficeReport({
    required this.listed,
    required this.description,
    required this.avoid,
    required this.version,
    required this.mine,
    required this.suspended,
    required this.profileHidden,
    required this.steps,
    this.person,
    this.talent,
    this.answer,
    this.reporter,
  });

  factory OfficeReport.fromJson(Map<String, dynamic> json) => OfficeReport(
    listed: ListedReport.fromJson(json),
    description: json['description'] as String,
    avoid: Avoid.values.firstWhere(
      (each) => each.code == json['avoid'],
      orElse: () => Avoid.nobody,
    ),
    version: json['version'] as int,
    mine: json['mine'] as bool,
    suspended: json['suspended'] as bool,
    profileHidden: json['profileHidden'] as bool,
    steps: [
      for (final step in json['steps'] as List<dynamic>)
        ReportStep.fromJson(step as Map<String, dynamic>),
    ],
    person: json['person'] as String?,
    talent: json['talent'] as String?,
    answer: json['answer'] as String?,
    reporter: ReportPerson.fromJson(json['reporter']),
  );

  final ListedReport listed;
  final String description;
  final Avoid avoid;

  /// The one that was read, so nobody writes over the change of another.
  final int version;

  /// The one who looks at it attends it.
  final bool mine;
  final bool suspended;
  final bool profileHidden;
  final List<ReportStep> steps;
  final String? person;

  /// The talent it is about, as it was read when it was reported.
  final String? talent;
  final String? answer;
  final ReportPerson? reporter;
}
