import 'church_role.dart';

class Account {
  const Account({
    required this.displayName,
    required this.code,
    required this.communityAccess,
    this.roles = const [],
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    displayName: json['displayName'] as String?,
    code: json['code'] as String,
    communityAccess: json['communityAccess'] as bool,
    roles: ChurchRole.fromCodes(json['roles'] as List<dynamic>),
  );

  final String? displayName;

  /// Tells apart people with the same name.
  final String code;

  /// Decided by the server; here it only chooses what to show.
  final bool communityAccess;

  final List<ChurchRole> roles;
}
