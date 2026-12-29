import '../../../../core/dates/church_dates.dart';
import '../../../privacy/domain/entities/own_data.dart';
import '../../../verification/domain/entities/declaration.dart';

/// Someone who waits for the church to recognize them.
class WaitingDeclaration {
  const WaitingDeclaration({
    required this.accountId,
    required this.legalName,
    required this.code,
    required this.sentAt,
  });

  factory WaitingDeclaration.fromJson(Map<String, dynamic> json) =>
      WaitingDeclaration(
        accountId: json['accountId'] as String,
        legalName: json['legalName'] as String,
        code: json['code'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
      );

  final String accountId;
  final String legalName;
  final String code;
  final DateTime sentAt;
}

class SimilarRecord {
  const SimilarRecord({
    required this.id,
    required this.record,
    required this.taken,
  });

  factory SimilarRecord.fromJson(Map<String, dynamic> json) => SimilarRecord(
    id: json['id'] as String,
    record: OfficialRecord.fromJson(json['record'] as Map<String, dynamic>),
    taken: json['taken'] as bool,
  );

  final String id;
  final OfficialRecord record;

  /// It belongs to another account.
  final bool taken;
}

/// What someone declared, beside the records that look like it.
class DeclarationReview {
  const DeclarationReview({
    required this.accountId,
    required this.declared,
    required this.sentOn,
    required this.version,
    required this.code,
    this.withdrawn = false,
    this.self = false,
    this.similar = const [],
  });

  factory DeclarationReview.fromJson(
    String accountId,
    Map<String, dynamic> json,
  ) {
    final sent = json['declaration'] as Map<String, dynamic>;
    return DeclarationReview(
      accountId: accountId,
      declared: Declaration.fromJson(sent),
      sentOn: toChurchTime(DateTime.parse(sent['sentAt'] as String)),
      version: sent['version'] as int,
      code: json['code'] as String,
      withdrawn: json['withdrawn'] as bool,
      self: json['self'] as bool,
      similar: [
        for (final item in json['similar'] as List<dynamic>)
          SimilarRecord.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final String accountId;
  final Declaration declared;
  final DateTime sentOn;
  final int version;
  final String code;

  /// The church took the verification of this account away before.
  final bool withdrawn;

  /// Someone else must answer it.
  final bool self;
  final List<SimilarRecord> similar;
}

/// A record found by its name.
class FoundRecord {
  const FoundRecord({required this.id, required this.legalName});

  final String id;
  final String legalName;
}

enum Membership {
  newcomer('NEWCOMER', 'Nuevo congregante'),
  recognized('RECOGNIZED', 'Congregante'),
  member('MEMBER', 'Miembro'),
  inactive('INACTIVE', 'Inactivo');

  const Membership(this.code, this.label);

  static Membership declaredAs(Relation relation) =>
      values.firstWhere((each) => each.code == relation.code);

  final String code;
  final String label;
}

enum Baptism {
  confirmed('CONFIRMED', 'Confirmado'),
  notBaptized('NOT_BAPTIZED', 'No se ha bautizado'),
  unverified('UNVERIFIED', 'Sin verificar');

  const Baptism(this.code, this.label);

  static Baptism declaredAs(DeclaredBaptism baptism) =>
      values.firstWhere((each) => each.code == baptism.code);

  final String code;
  final String label;
}

/// What someone declared and the office must compare, one by one.
enum Checked {
  legalName('LEGAL_NAME'),
  birthDate('BIRTH_DATE'),
  membership('MEMBERSHIP'),
  attendingSince('ATTENDING_SINCE'),
  baptism('BAPTISM');

  const Checked(this.code);

  final String code;
}

/// What the office writes when the person had no record.
class NewRecord {
  const NewRecord({
    required this.legalName,
    required this.membership,
    required this.baptism,
    required this.note,
    this.birthDate,
    this.attendingSince,
    this.baptizedOn,
    this.checked = const {},
  });

  final String legalName;
  final Membership membership;
  final Baptism baptism;
  final DateTime? birthDate;
  final DateTime? attendingSince;
  final DateTime? baptizedOn;

  /// How it was checked.
  final String note;
  final Set<Checked> checked;
}
