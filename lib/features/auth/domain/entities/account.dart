import 'church_role.dart';

class Account {
  const Account({
    required this.displayName,
    required this.code,
    required this.communityAccess,
    this.roles = const [],
    this.responsibilities = const [],
    this.secondFactorNeeded = false,
    this.verifiesPeople = false,
    this.suspendsPeople = false,
    this.attendsReports = false,
    this.reviewsPrayers = false,
    this.approvesGroups = false,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    displayName: json['displayName'] as String?,
    code: json['code'] as String,
    communityAccess: json['communityAccess'] as bool,
    roles: ChurchRole.fromCodes(json['roles'] as List<dynamic>),
    responsibilities: [
      for (final item in json['responsibilities'] as List<dynamic>? ?? const [])
        ?Responsibility.fromJson(item as Map<String, dynamic>),
    ],
    secondFactorNeeded: json['secondFactorNeeded'] as bool? ?? false,
    verifiesPeople: json['verifiesPeople'] as bool? ?? false,
    suspendsPeople: json['suspendsPeople'] as bool? ?? false,
    attendsReports: json['attendsReports'] as bool? ?? false,
    reviewsPrayers: json['reviewsPrayers'] as bool? ?? false,
    approvesGroups: json['approvesGroups'] as bool? ?? false,
  );

  final String? displayName;

  /// Tells apart people with the same name.
  final String code;

  /// Decided by the server; here it only chooses what to show.
  final bool communityAccess;

  final List<ChurchRole> roles;

  /// Groups, ministries and sectors this person leads.
  final List<Responsibility> responsibilities;

  /// Ready to be shown, such as «Líder de grupo: Grupo Norte».
  List<String> get roleNames {
    final led = {for (final item in responsibilities) item.role};
    final general = roles.where((role) => !led.contains(role));
    return [
      if (general.isNotEmpty) general.map((role) => role.label).join(', '),
      for (final item in responsibilities) '${item.role.label}: ${item.name}',
    ];
  }

  /// Some roles wait until this person signs in with a second factor.
  final bool secondFactorNeeded;

  final bool verifiesPeople;
  final bool suspendsPeople;
  final bool attendsReports;
  final bool reviewsPrayers;
  final bool approvesGroups;

  /// Has something to do in the administration of the phone.
  bool get opensOffice =>
      verifiesPeople || suspendsPeople || attendsReports || reviewsPrayers;
}

/// A role that only works in one group, ministry or sector.
class Responsibility {
  const Responsibility({required this.role, required this.name});

  /// Null for a role this version does not know.
  static Responsibility? fromJson(Map<String, dynamic> json) {
    final role = ChurchRole.fromCodes([json['role']]).firstOrNull;
    return role == null
        ? null
        : Responsibility(role: role, name: json['scopeName'] as String);
  }

  final ChurchRole role;
  final String name;
}
