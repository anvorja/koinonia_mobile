import '../../../auth/domain/entities/church_role.dart';
import '../../../privacy/domain/entities/own_data.dart';

/// Someone the church has registered, with or without an account.
class ListedRecord {
  const ListedRecord({
    required this.id,
    required this.legalName,
    required this.hasAccount,
    required this.roles,
    this.campus,
  });

  factory ListedRecord.fromJson(Map<String, dynamic> json) => ListedRecord(
    id: json['id'] as String,
    legalName: json['legalName'] as String,
    hasAccount: json['hasAccount'] as bool,
    roles: ChurchRole.fromCodes(json['roles'] as List<dynamic>? ?? const []),
    campus: json['campus'] as String?,
  );

  final String id;
  final String legalName;
  final bool hasAccount;
  final List<ChurchRole> roles;
  final String? campus;
}

/// Some of those that match, and how many there are.
class FoundRecords {
  const FoundRecords({required this.total, required this.items});

  final int total;
  final List<ListedRecord> items;
}

class PersonFile {
  const PersonFile({
    required this.name,
    this.code,
    this.official,
    this.written = const PersonalData(),
    this.mayContact,
  });

  factory PersonFile.fromJson(Map<String, dynamic> json) {
    final official = switch (json['official']) {
      final Map<String, dynamic> data => OfficialRecord.fromJson(data),
      _ => null,
    };
    final contact = json['contact'] as Map<String, dynamic>?;
    return PersonFile(
      name:
          official?.legalName ?? json['displayName'] as String? ?? 'Sin nombre',
      code: json['code'] as String?,
      official: official,
      written: contact == null
          ? const PersonalData()
          : PersonalData.fromJson(contact),
      mayContact: contact?['mayContact'] as bool?,
    );
  }

  final String name;

  /// Null while the person has no account.
  final String? code;
  final OfficialRecord? official;

  /// Nobody has verified it.
  final PersonalData written;

  /// Null when the person shares nothing with the church.
  final bool? mayContact;
}
