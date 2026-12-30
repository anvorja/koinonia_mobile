import '../../../auth/domain/entities/church_role.dart';
import '../../../privacy/domain/entities/own_data.dart';

/// A role that someone has now.
class HeldRole {
  const HeldRole({
    required this.id,
    required this.role,
    this.scopeId,
    this.scopeName,
    this.lastDay,
  });

  /// Null for a role this version does not know.
  static HeldRole? fromJson(Map<String, dynamic> json) {
    final role = ChurchRole.fromCodes([json['role']]).firstOrNull;
    return role == null
        ? null
        : HeldRole(
            id: json['id'] as String,
            role: role,
            scopeId: json['scopeId'] as String?,
            scopeName: json['scopeName'] as String?,
            lastDay: switch (json['lastDay']) {
              final String day => DateTime.parse(day),
              _ => null,
            },
          );
  }

  final String id;
  final ChurchRole role;

  /// The group, ministry or sector it leads.
  final String? scopeId;
  final String? scopeName;
  final DateTime? lastDay;

  String get label =>
      scopeName == null ? role.label : '${role.label}: $scopeName';
}

/// A group, ministry or sector that someone may lead.
class ChurchScope {
  const ChurchScope({required this.id, required this.name, required this.kind});

  factory ChurchScope.fromJson(Map<String, dynamic> json) => ChurchScope(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: ScopeKind.values.firstWhere((each) => each.code == json['kind']),
  );

  final String id;
  final String name;
  final ScopeKind kind;
}

/// Someone with an account, for who gives roles or may suspend it.
class OfficePerson {
  const OfficePerson({
    required this.id,
    required this.name,
    required this.code,
    required this.suspended,
    this.verified = false,
    this.roles = const [],
    this.self = false,
    this.superAdmin = false,
    this.reason,
    this.suspendedUntil,
    this.closed = false,
    this.closedReason,
    this.undoUntil,
    this.relation,
  });

  factory OfficePerson.fromJson(Map<String, dynamic> json) => OfficePerson(
    id: json['id'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
    code: json['code'] as String,
    suspended: json['suspended'] as bool,
    verified: json['verification'] == 'VERIFIED',
    roles: [
      for (final item in json['roles'] as List<dynamic>)
        ?HeldRole.fromJson(item as Map<String, dynamic>),
    ],
    self: json['self'] as bool,
    superAdmin: json['superAdmin'] as bool,
    relation: relationNamed(json['relation']),
    reason: (json['suspension'] as Map<String, dynamic>?)?['reason'] as String?,
    closed: json['closed'] as bool? ?? false,
    closedReason:
        (json['closure'] as Map<String, dynamic>?)?['reason'] as String?,
    undoUntil: DateTime.tryParse(
      (json['closure'] as Map<String, dynamic>?)?['lastDay'] as String? ?? '',
    ),
    suspendedUntil: DateTime.tryParse(
      (json['suspension'] as Map<String, dynamic>?)?['lastDay'] as String? ??
          '',
    ),
  );

  final String id;
  final String name;

  /// Tells apart people with the same name.
  final String code;
  final bool suspended;
  final bool verified;
  final List<HeldRole> roles;
  final bool self;

  /// Nobody can change this account.
  final bool superAdmin;

  /// With the church, as the office confirmed it. Null while there is nothing.
  final String? relation;

  /// Why it is suspended.
  final String? reason;

  /// Deleted, with everything still kept until [undoUntil].
  final bool closed;
  final String? closedReason;
  final DateTime? undoUntil;

  /// Last day of the suspension. Null until someone ends it.
  final DateTime? suspendedUntil;

  bool get canChange => !self && !superAdmin;

  /// Suspending also stops the roles, so it needs power over all of them.
  bool isBelow(List<ChurchRole> grantable) =>
      canChange && roles.every((held) => grantable.contains(held.role));

  /// Worth offering. The server checks every one again.
  List<ChurchRole> offers(List<ChurchRole> grantable) => [
    if (canChange && !suspended && !closed)
      for (final role in grantable)
        if ((role.leads != null || !roles.any((held) => held.role == role)) &&
            (verified || role == ChurchRole.technicalAdmin))
          role,
  ];
}
