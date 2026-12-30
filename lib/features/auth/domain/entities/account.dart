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
    this.closesAccounts = false,
    this.attendsReports = false,
    this.reviewsPrayers = false,
    this.approvesGroups = false,
    this.seesCoverage = false,
    this.seesDistribution = false,
    this.organizesService = false,
    this.clearsVolunteers = false,
    this.welcomesPeople = false,
    this.caresAtHome = false,
    this.attendsNeeds = false,
    this.editsAgenda = false,
    this.grantableRoles = const [],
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
    closesAccounts: json['closesAccounts'] as bool? ?? false,
    attendsReports: json['attendsReports'] as bool? ?? false,
    reviewsPrayers: json['reviewsPrayers'] as bool? ?? false,
    approvesGroups: json['approvesGroups'] as bool? ?? false,
    seesCoverage: json['seesCoverage'] as bool? ?? false,
    seesDistribution: json['seesDistribution'] as bool? ?? false,
    organizesService: json['organizesService'] as bool? ?? false,
    clearsVolunteers: json['clearsVolunteers'] as bool? ?? false,
    welcomesPeople: json['welcomesPeople'] as bool? ?? false,
    caresAtHome: json['caresAtHome'] as bool? ?? false,
    attendsNeeds: json['attendsNeeds'] as bool? ?? false,
    editsAgenda: json['editsAgenda'] as bool? ?? false,
    grantableRoles: ChurchRole.fromCodes(
      json['grantableRoles'] as List<dynamic>? ?? const [],
    ),
  );

  final String? displayName;

  /// Tells apart people with the same name.
  final String code;

  /// Decided by the server; here it only chooses what to show.
  final bool communityAccess;

  final List<ChurchRole> roles;

  /// Only runs the platform: it takes no part in the community.
  bool get technical => roles.contains(ChurchRole.superAdmin);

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

  /// May delete an account.
  final bool closesAccounts;
  final bool attendsReports;
  final bool reviewsPrayers;
  final bool approvesGroups;

  /// Sees how many people wait for a group, in their sector or in all the city.
  final bool seesCoverage;

  /// Sees how many people live in each comuna, never who.
  final bool seesDistribution;

  /// Leads a ministry, or is a pastor.
  final bool organizesService;

  /// Says who may do delicate tasks.
  final bool clearsVolunteers;

  /// Accompanies who is new in the church.
  final bool welcomesPeople;

  /// Arranges the visits to who needs help at home.
  final bool caresAtHome;

  /// Decides who receives what others give.
  final bool attendsNeeds;
  final bool editsAgenda;

  /// Those that this person may give or take away.
  final List<ChurchRole> grantableRoles;

  bool get managesPeople => suspendsPeople || grantableRoles.isNotEmpty;

  /// Has something to do in the administration of the phone.
  bool get opensOffice =>
      verifiesPeople ||
      managesPeople ||
      attendsReports ||
      reviewsPrayers ||
      approvesGroups ||
      seesCoverage ||
      seesDistribution ||
      clearsVolunteers ||
      welcomesPeople ||
      caresAtHome ||
      attendsNeeds ||
      editsAgenda;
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
