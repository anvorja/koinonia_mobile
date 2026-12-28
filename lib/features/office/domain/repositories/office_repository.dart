import '../../../visits/domain/entities/visit.dart';
import '../entities/office_declaration.dart';
import '../entities/office_person.dart';
import '../entities/office_prayer.dart';
import '../entities/office_report.dart';
import '../entities/office_visit.dart';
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

  Future<List<WaitingDeclaration>> declarations();

  /// The server records each reading.
  Future<DeclarationReview> declaration(String accountId);

  /// Those that no account has yet.
  Future<List<FoundRecord>> freeRecords(String name);

  Future<void> joinRecord(
    DeclarationReview review,
    String recordId,
    String note,
  );

  /// With [anyway], although it looks like someone already registered.
  Future<void> registerPerson(
    DeclarationReview review,
    NewRecord record, {
    required bool anyway,
  });

  Future<void> rejectDeclaration(DeclarationReview review, String reason);

  Future<List<OfficePrayer>> prayers();

  Future<void> publishPrayer(OfficePrayer prayer);

  Future<void> returnPrayer(OfficePrayer prayer, String reason);

  Future<void> receivePrayer(OfficePrayer prayer);

  Future<List<OfficeVisit>> visits();

  /// The server records each reading.
  Future<HomeAddress> visitAddress(String visitId);

  Future<void> chooseVisitor(OfficeVisit visit, String code);

  Future<void> closeVisit(OfficeVisit visit, {required bool done});
}
