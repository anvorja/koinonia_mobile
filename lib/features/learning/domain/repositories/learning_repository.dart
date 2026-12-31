import '../entities/learning.dart';

abstract interface class LearningRepository {
  Future<Learning> all();

  /// A new one, or a correction of [known], which was not published.
  Future<void> saveWorkshop(WorkshopDetails details, {Workshop? known});

  Future<void> cancelWorkshop(Workshop workshop, String reason);

  /// Without a minor, the person themselves.
  Future<void> signUp(String workshopId, {String? minorId});

  Future<void> leave(String workshopId, String seatId);

  Future<List<Guest>> guests(String workshopId, {required bool byOffice});

  Future<void> offerMentor(MentorDraft draft);

  Future<void> withdrawMentor();

  Future<void> ask(String mentorId, Terms terms, {String? minorId});

  Future<void> answer(Mentoring mentoring, Terms terms);

  Future<void> close(Mentoring mentoring);

  Future<LearningBoard> board();

  Future<void> publish(Proposal proposal);

  /// Also takes back what was published.
  Future<void> refuse(Proposal proposal, String reason);

  Future<void> stop(String mentoringId);

  /// Only who runs the platform, and only what is published.
  Future<void> takeDownWorkshop(String id, String reason);

  Future<void> takeDownMentor(String accountId, String reason);
}
