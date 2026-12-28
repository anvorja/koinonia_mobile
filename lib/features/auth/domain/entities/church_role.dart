/// Same codes as the server. Roles are given from the web.
enum ChurchRole {
  superAdmin('SUPER_ADMIN', 'Superadministrador'),
  pastor('PASTOR', 'Pastor'),
  secretary('SECRETARY', 'Secretaría'),
  careTeam('CARE_TEAM', 'Equipo de protección'),
  welcomeTeam('WELCOME_TEAM', 'Equipo de bienvenida'),
  ministryLeader('MINISTRY_LEADER', 'Líder de ministerio'),
  territorialCoordinator('TERRITORIAL_COORDINATOR', 'Coordinador territorial'),
  groupLeader('GROUP_LEADER', 'Líder de grupo'),
  churchAdmin('CHURCH_ADMIN', 'Administrador de la iglesia'),
  technicalAdmin('TECHNICAL_ADMIN', 'Administrador técnico');

  const ChurchRole(this.code, this.label);

  final String code;
  final String label;

  /// Skips codes this version does not know, so an older app keeps working.
  static List<ChurchRole> fromCodes(List<dynamic> codes) => [
    for (final role in values)
      if (codes.contains(role.code)) role,
  ];
}
