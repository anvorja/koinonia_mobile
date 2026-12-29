import '../../../visits/domain/entities/visit.dart';
import '../entities/care.dart';

abstract interface class CareRepository {
  /// Null when this person has not asked for help.
  Future<OwnCare?> own();

  /// Asks, or corrects what was asked.
  Future<void> ask(Set<Help> help);

  Future<void> withdraw();

  Future<void> answer(String visitId, {required bool accepted});

  /// Without [aboutId] it is about nobody of the case.
  Future<void> report(String caseId, String text, {String? aboutId});

  Future<List<AssignedCare>> assigned();

  Future<HomeAddress> address(String visitId);

  Future<void> finish(String visitId);

  Future<void> cannotGo(String visitId);

  /// For the pastors and the care team.
  Future<CareDesk> desk();

  /// Without [accountId] it is the reader.
  Future<void> give(CareCase care, {String? accountId});

  /// Null when the person does not let the church call them.
  Future<String?> phone(CareCase care);

  Future<void> propose(
    CareCase care,
    DateTime day,
    String at,
    Set<String> companions,
  );

  /// What a person without the application answered.
  Future<void> acceptFor(CareCase care, CareVisit visit);

  Future<void> cancel(CareCase care, CareVisit visit);

  Future<void> talked(CareCase care);

  Future<void> close(CareCase care);

  Future<List<CareIncident>> incidents();

  Future<void> review(CareIncident incident, String outcome);
}
