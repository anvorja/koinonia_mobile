import '../../../auth/domain/entities/account.dart';

/// What may wait for an answer of the church, in the order of the web.
enum OfficeWork {
  reports('Denuncias', 'reports'),
  verifications('Verificaciones', 'declarations'),
  talents('Profesiones por comprobar', 'talent-reviews'),
  minors('Representantes de menores', 'minors'),
  dataRequests('Solicitudes sobre datos', 'data-requests'),
  prayers('Peticiones de oración', 'prayers'),
  visits('Visitas', 'visits'),
  groups('Propuestas de grupos', 'groups');

  const OfficeWork(this.label, this.path);

  final String label;

  /// Its list in the server, below the administration.
  final String path;

  /// Decided by the server; here it only avoids asking for what it would refuse.
  bool isFor(Account account) => switch (this) {
    reports => account.attendsReports,
    prayers => account.reviewsPrayers,
    groups => account.approvesGroups,
    _ => account.verifiesPeople,
  };

  /// Some lists also have what does not wait, or what someone else must answer.
  bool waits(Map<String, dynamic> item) => switch (this) {
    prayers || groups => item['own'] != true,
    visits => item['status'] == 'REQUESTED',
    minors => item['status'] == 'OPEN',
    _ => true,
  };
}
