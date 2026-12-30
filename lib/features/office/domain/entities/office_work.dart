import '../../../auth/domain/entities/account.dart';

/// What may wait for an answer of the church, in the order of the web.
enum OfficeWork {
  reports('Denuncias', 'reports', 'denuncias'),
  verifications('Verificaciones', 'declarations', 'verificaciones'),
  talents('Profesiones por comprobar', 'talent-reviews'),
  minors('Representantes de menores', 'minors'),
  dataRequests('Solicitudes sobre datos', 'data-requests'),
  prayers('Peticiones de oración', 'prayers', 'oracion'),
  visits('Visitas', 'visits', 'visitas'),
  groups('Propuestas de grupos', 'groups', 'propuestas'),
  homes('Casas ofrecidas', 'home-offers', 'casas'),
  clearances('Tareas delicadas', 'clearances', 'autorizaciones'),
  newcomers('Personas nuevas', 'newcomers', 'nuevos'),
  care('Acompañamiento en casa', 'care', 'acompanamiento'),
  questions('Preguntas', 'assistant/requests', 'preguntas'),
  market('Emprendimientos y empleos', 'market', 'emprendimientos'),
  learning('Talleres y mentorías', 'learning', 'talleres'),
  sharing('Donaciones y préstamos', 'sharing', 'donaciones'),
  store('Inventario de donaciones', 'store', 'inventario');

  const OfficeWork(this.label, this.path, [this.page]);

  final String label;

  /// Its list in the server, below the administration.
  final String path;

  /// Its page in the app; null while it is answered only on the web.
  final String? page;

  /// Decided by the server; here it only avoids asking for what it would refuse.
  bool isFor(Account account) => switch (this) {
    reports => account.attendsReports,
    prayers => account.reviewsPrayers,
    groups || homes => account.approvesGroups,
    clearances => account.clearsVolunteers,
    newcomers => account.welcomesPeople,
    care => account.caresAtHome,
    questions || market || learning || sharing || store => account.attendsNeeds,
    _ => account.verifiesPeople,
  };

  /// Some lists also have what does not wait, or what someone else must answer.
  bool waits(Map<String, dynamic> item) => switch (this) {
    prayers || groups || clearances => item['own'] != true,
    homes =>
      item['own'] != true &&
          (item['offer'] as Map<String, dynamic>)['status'] == 'WAITING',
    newcomers => item['waiting'] == true,
    care =>
      item['status'] == 'WAITING' ||
          item['mine'] == true && item['talkPending'] == true,
    visits => item['status'] == 'REQUESTED',
    minors => item['status'] == 'OPEN',
    questions => item['answer'] == null,
    market || learning => item['status'] == 'WAITING' && item['own'] != true,
    _ => true,
  };
}
