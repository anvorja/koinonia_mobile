import '../entities/emergency.dart';

abstract interface class EmergencyRepository {
  Future<CurrentEmergencies> current();

  /// Without needs, the person is well.
  Future<void> answer(String id, OwnAnswer answer);

  Future<void> forget(String id);

  Future<void> offer(String id, Set<Aid> aids, String details);

  Future<void> withdrawOffer(String id);

  Future<List<EmergencyTask>> tasks();

  Future<void> answerTask(String taskId, {required bool going});

  /// Each reading is recorded.
  Future<HelpPlace> place(String taskId);

  Future<void> finish(String taskId);

  Future<List<LedEmergency>> led();

  Future<void> open(EmergencyDraft draft);

  Future<EmergencyBoard> board(String id);

  Future<void> publish(String id, BulletinDraft draft);

  Future<void> avoid(LedEmergency emergency, String closedZones);

  Future<void> close(LedEmergency emergency);

  Future<void> letIn(String id, String accountId);

  Future<void> takeOut(String id, String accountId);

  /// Who sends them checked that the place is not in a closed zone.
  Future<void> send(String id, String accountId, Set<String> helpers);

  Future<void> callOff(String id, String taskId);
}
