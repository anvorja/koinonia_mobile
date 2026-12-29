/// The part of the church that a role leads.
enum ScopeKind {
  group('GROUP', 'Grupo', 'grupos'),
  ministry('MINISTRY', 'Ministerio', 'ministerios'),
  sector('SECTOR', 'Sector', 'sectores');

  const ScopeKind(this.code, this.label, this.many);

  final String code;
  final String label;
  final String many;
}

/// Same codes as the server.
enum ChurchRole {
  superAdmin('SUPER_ADMIN', 'Superadministrador'),
  pastor('PASTOR', 'Pastor'),
  secretary('SECRETARY', 'Secretaría'),
  careTeam('CARE_TEAM', 'Equipo de protección'),
  welcomeTeam('WELCOME_TEAM', 'Equipo de bienvenida'),
  ministryLeader('MINISTRY_LEADER', 'Líder de ministerio', ScopeKind.ministry),
  territorialCoordinator(
    'TERRITORIAL_COORDINATOR',
    'Coordinador territorial',
    ScopeKind.sector,
  ),
  groupLeader('GROUP_LEADER', 'Líder de grupo', ScopeKind.group),
  churchAdmin('CHURCH_ADMIN', 'Administrador de la iglesia'),
  technicalAdmin('TECHNICAL_ADMIN', 'Administrador técnico');

  const ChurchRole(this.code, this.label, [this.leads]);

  final String code;
  final String label;

  /// Null when it is for the whole church.
  final ScopeKind? leads;

  /// Skips codes this version does not know, so an older app keeps working.
  static List<ChurchRole> fromCodes(List<dynamic> codes) => [
    for (final role in values)
      if (codes.contains(role.code)) role,
  ];
}
