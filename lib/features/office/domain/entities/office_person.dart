import '../../../auth/domain/entities/church_role.dart';

/// Someone with an account, for who may suspend it.
class OfficePerson {
  const OfficePerson({
    required this.id,
    required this.name,
    required this.code,
    required this.suspended,
    this.roles = const [],
    this.self = false,
    this.superAdmin = false,
    this.reason,
  });

  factory OfficePerson.fromJson(Map<String, dynamic> json) => OfficePerson(
    id: json['id'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    suspended: json['suspended'] as bool,
    roles: ChurchRole.fromCodes([
      for (final item in json['roles'] as List<dynamic>)
        (item as Map<String, dynamic>)['role'],
    ]),
    self: json['self'] as bool,
    superAdmin: json['superAdmin'] as bool,
    reason: (json['suspension'] as Map<String, dynamic>?)?['reason'] as String?,
  );

  final String id;
  final String name;

  /// Tells apart people with the same name.
  final String code;
  final bool suspended;
  final List<ChurchRole> roles;
  final bool self;

  /// Nobody can change this account.
  final bool superAdmin;

  /// Why it is suspended.
  final String? reason;

  bool get canChange => !self && !superAdmin;
}
