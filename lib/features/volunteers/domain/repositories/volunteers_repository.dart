import '../entities/volunteering.dart';

abstract interface class VolunteersRepository {
  Future<VolunteerBoard> board();

  Future<void> offer(String id, String message);

  /// Stops serving, or takes back what was offered.
  Future<void> leave(String id);

  /// For who leads a ministry, and for the pastors.
  Future<ServiceDesk> desk();

  Future<void> publish(Ministry ministry, Risk risk, ServiceDraft draft);

  Future<void> edit(OrganizedService service, ServiceDraft draft);

  Future<void> close(OrganizedService service);

  Future<void> cancel(OrganizedService service, String reason);

  Future<List<Volunteer>> people(String id);

  Future<void> answer(String id, String accountId, {required bool accepted});

  Future<void> dismiss(String id, String accountId);
}
