import '../entities/office_person.dart';
import '../entities/office_report.dart';
import '../entities/office_work.dart';

abstract interface class OfficeRepository {
  /// How many wait. Nothing else of the list is kept.
  Future<int> waiting(OfficeWork work);

  Future<List<ListedReport>> reports({required bool closed});

  /// The server records each reading.
  Future<OfficeReport> report(String id);

  Future<void> take(OfficeReport report);

  /// An empty code undoes it.
  Future<void> linkAccount(OfficeReport report, String code);

  Future<void> addNote(String reportId, String text);

  Future<void> hideProfile(String reportId, String reason);

  Future<void> showProfile(String reportId);

  Future<void> close(OfficeReport report, ReportOutcome outcome, String answer);

  Future<void> reopen(OfficeReport report, String reason);

  /// Everyone who has a role, or the people that match the text.
  Future<List<OfficePerson>> people(String text);

  Future<void> suspend(String personId, String reason);

  Future<void> reactivate(String personId);
}
