import '../../../auth/domain/entities/church_role.dart';
import '../../../visits/domain/entities/visit.dart';
import '../../../volunteers/domain/entities/volunteering.dart';
import '../entities/office_clearance.dart';
import '../entities/office_declaration.dart';
import '../entities/office_event.dart';
import '../entities/office_group.dart';
import '../entities/office_person.dart';
import '../entities/office_prayer.dart';
import '../entities/office_record.dart';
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

  Future<void> suspend(String personId, String reason, {DateTime? lastDay});

  /// Everything of the person is erased after a while. The [code] is theirs.
  Future<void> closeAccount(String personId, String reason, String code);

  Future<void> reopenAccount(String personId);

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

  /// What the community reads now.
  Future<List<OfficePrayer>> publishedPrayers();

  Future<void> publishPrayer(OfficePrayer prayer);

  Future<void> returnPrayer(OfficePrayer prayer, String reason);

  Future<void> receivePrayer(OfficePrayer prayer);

  Future<List<OfficeVisit>> visits();

  /// The server records each reading.
  Future<HomeAddress> visitAddress(String visitId);

  Future<void> chooseVisitor(OfficeVisit visit, String code);

  Future<void> closeVisit(OfficeVisit visit, {required bool done});

  Future<List<WaitingGroup>> waitingGroups();

  Future<void> approveGroup(WaitingGroup group);

  Future<void> refuseGroup(
    WaitingGroup group,
    GroupRefusal refusal,
    String reason,
  );

  Future<List<OfficialGroup>> officialGroups();

  Future<void> changeLeader(OfficialGroup group, String code);

  Future<void> pauseGroup(OfficialGroup group, String reason);

  Future<void> resumeGroup(OfficialGroup group);

  Future<ClearanceDesk> clearances();

  Future<void> clearVolunteer(
    String code,
    Risk risk,
    String basis,
    DateTime until,
  );

  Future<void> revokeClearance(Clearance clearance);

  Future<List<OfficeEvent>> events();

  Future<void> saveEvent(OfficeEvent event, EventDetails details);

  /// A draft, or one that had been cancelled.
  Future<void> publishEvent(OfficeEvent event);

  Future<void> cancelEvent(OfficeEvent event);

  /// Without a last day it has no end.
  Future<void> giveRole(
    OfficePerson person,
    ChurchRole role, {
    ChurchScope? scope,
    DateTime? lastDay,
  });

  Future<void> takeRole(OfficePerson person, HeldRole held);

  Future<List<ChurchScope>> scopes();

  Future<FoundRecords> records(String name);

  /// The server records each reading.
  Future<PersonFile> personFile(String recordId);
}
