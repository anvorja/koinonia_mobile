import '../../../../core/dates/church_dates.dart';

/// In the words of the person who answers.
enum Relation {
  newcomer('NEWCOMER', 'Estoy empezando a asistir'),
  recognized('RECOGNIZED', 'Asisto, pero no soy miembro'),
  member('MEMBER', 'Soy miembro');

  const Relation(this.code, this.label);

  final String code;
  final String label;
}

enum DeclaredBaptism {
  unsaid('UNVERIFIED', 'Prefiero contarlo después'),
  yes('CONFIRMED', 'Sí'),
  no('NOT_BAPTIZED', 'Todavía no');

  const DeclaredBaptism(this.code, this.label);

  final String code;
  final String label;
}

/// What a person says about themselves so the church can recognize them. The
/// church has not confirmed it.
class Declaration {
  const Declaration({
    this.legalName = '',
    this.birthDate,
    this.relation = Relation.newcomer,
    this.attendingSince,
    this.baptism = DeclaredBaptism.unsaid,
    this.phone,
    this.reference,
  });

  factory Declaration.fromJson(Map<String, dynamic> json) => Declaration(
    legalName: json['legalName'] as String,
    birthDate: _day(json['birthDate']),
    relation: Relation.values.firstWhere(
      (option) => option.code == json['membership'],
      orElse: () => Relation.newcomer,
    ),
    attendingSince: _day(json['attendingSince']),
    baptism: DeclaredBaptism.values.firstWhere(
      (option) => option.code == json['baptism'],
      orElse: () => DeclaredBaptism.unsaid,
    ),
    phone: json['phone'] as String?,
    reference: json['reference'] as String?,
  );

  final String legalName;
  final DateTime? birthDate;
  final Relation relation;
  final DateTime? attendingSince;
  final DeclaredBaptism baptism;
  final String? phone;

  /// Who knows them in the church.
  final String? reference;
}

/// One that the office already has.
class SentDeclaration {
  const SentDeclaration({
    required this.content,
    required this.sentOn,
    this.rejected = false,
    this.answer,
  });

  /// Null when the person has not sent any.
  static SentDeclaration? fromJson(Map<String, dynamic> json) =>
      switch (json['declaration']) {
        final Map<String, dynamic> sent => SentDeclaration(
          content: Declaration.fromJson(sent),
          sentOn: toChurchTime(DateTime.parse(sent['sentAt'] as String)),
          rejected: sent['status'] == 'REJECTED',
          answer: sent['answer'] as String?,
        ),
        _ => null,
      };

  final Declaration content;
  final DateTime sentOn;
  final bool rejected;

  /// Why it was not accepted.
  final String? answer;
}

DateTime? _day(Object? text) =>
    text == null ? null : DateTime.parse(text as String);
