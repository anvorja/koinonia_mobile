import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../../visits/domain/entities/visit.dart';
import '../../domain/entities/office_declaration.dart';
import '../../domain/entities/office_person.dart';
import '../../domain/entities/office_prayer.dart';
import '../../domain/entities/office_report.dart';
import '../../domain/entities/office_visit.dart';
import '../../domain/entities/office_work.dart';
import '../../domain/repositories/office_repository.dart';

class OfficeRepositoryImpl implements OfficeRepository {
  const OfficeRepositoryImpl(this._api);

  static const _admin = '/api/v1/admin';
  static const _reports = '$_admin/reports';
  static const _accounts = '$_admin/accounts';
  static const _declarations = '$_admin/declarations';
  static const _prayers = '$_admin/prayers';
  static const _visits = '$_admin/visits';

  final ApiClient _api;

  Future<List<Map<String, dynamic>>> _list(String path) async => [
    for (final item in await _api.get<List<dynamic>>(path))
      item as Map<String, dynamic>,
  ];

  @override
  Future<int> waiting(OfficeWork work) async =>
      (await _list('$_admin/${work.path}')).where(work.waits).length;

  @override
  Future<List<ListedReport>> reports({required bool closed}) async => [
    for (final item in await _list('$_reports?closed=$closed'))
      ListedReport.fromJson(item),
  ];

  @override
  Future<OfficeReport> report(String id) async =>
      OfficeReport.fromJson(await _api.get('$_reports/$id'));

  @override
  Future<void> take(OfficeReport report) => _api.post<Object?>(
    '$_reports/${report.listed.id}/assignment',
    {'version': report.version},
  );

  @override
  Future<void> linkAccount(OfficeReport report, String code) =>
      _api.put<Object?>('$_reports/${report.listed.id}/account', {
        'code': code.trim(),
        'version': report.version,
      });

  @override
  Future<void> addNote(String reportId, String text) =>
      _api.post<Object?>('$_reports/$reportId/notes', {'text': text});

  @override
  Future<void> hideProfile(String reportId, String reason) =>
      _api.put<Object?>('$_reports/$reportId/hidden-profile', {'text': reason});

  @override
  Future<void> showProfile(String reportId) =>
      _api.delete('$_reports/$reportId/hidden-profile');

  @override
  Future<void> close(
    OfficeReport report,
    ReportOutcome outcome,
    String answer,
  ) => _api.post<Object?>('$_reports/${report.listed.id}/closure', {
    'outcome': outcome.code,
    'answer': answer,
    'version': report.version,
  });

  @override
  Future<void> reopen(OfficeReport report, String reason) => _api.post<Object?>(
    '$_reports/${report.listed.id}/reopening',
    {'reason': reason, 'version': report.version},
  );

  @override
  Future<List<OfficePerson>> people(String text) async => [
    for (final item in await _list(
      '$_accounts?query=${Uri.encodeQueryComponent(text)}',
    ))
      OfficePerson.fromJson(item),
  ];

  @override
  Future<void> suspend(String personId, String reason) =>
      _api.put<Object?>('$_accounts/$personId/suspension', {'reason': reason});

  @override
  Future<void> reactivate(String personId) =>
      _api.delete('$_accounts/$personId/suspension');

  @override
  Future<List<WaitingDeclaration>> declarations() async => [
    for (final item in await _list(_declarations))
      WaitingDeclaration.fromJson(item),
  ];

  @override
  Future<DeclarationReview> declaration(String accountId) async =>
      DeclarationReview.fromJson(
        accountId,
        await _api.get('$_declarations/$accountId'),
      );

  @override
  Future<List<FoundRecord>> freeRecords(String name) async {
    final found = await _api.get<Map<String, dynamic>>(
      '$_admin/records?name=${Uri.encodeQueryComponent(name)}&page=0',
    );
    return [
      for (final item in found['items'] as List<dynamic>)
        if (item case {
          'hasAccount': false,
          'id': final String id,
          'legalName': final String legalName,
        })
          FoundRecord(id: id, legalName: legalName),
    ];
  }

  @override
  Future<void> joinRecord(
    DeclarationReview review,
    String recordId,
    String note,
  ) => _api.post<Object?>('$_declarations/${review.accountId}/join', {
    'recordId': recordId,
    'note': note,
    'version': review.version,
  });

  @override
  Future<void> registerPerson(
    DeclarationReview review,
    NewRecord record, {
    required bool anyway,
  }) => _api.post<Object?>('$_declarations/${review.accountId}/record', {
    'legalName': record.legalName,
    'membership': record.membership.code,
    'birthDate': _day(record.birthDate),
    'attendingSince': _day(record.attendingSince),
    'baptism': record.baptism.code,
    'baptizedOn': _day(record.baptizedOn),
    'note': record.note,
    'confirmed': [for (final fact in record.checked) fact.code],
    'version': review.version,
    'anyway': anyway,
  });

  static String? _day(DateTime? day) => day == null ? null : toIsoDay(day);

  @override
  Future<void> rejectDeclaration(DeclarationReview review, String reason) =>
      _api.post<Object?>('$_declarations/${review.accountId}/rejection', {
        'reason': reason,
        'version': review.version,
      });

  @override
  Future<List<OfficePrayer>> prayers() async => [
    for (final item in await _list(_prayers)) OfficePrayer.fromJson(item),
  ];

  @override
  Future<void> publishPrayer(OfficePrayer prayer) => _api.post<Object?>(
    '$_prayers/${prayer.id}/publication',
    {'version': prayer.version},
  );

  @override
  Future<void> returnPrayer(OfficePrayer prayer, String reason) =>
      _api.post<Object?>('$_prayers/${prayer.id}/return', {
        'reason': reason,
        'version': prayer.version,
      });

  @override
  Future<void> receivePrayer(OfficePrayer prayer) => _api.post<Object?>(
    '$_prayers/${prayer.id}/reception',
    {'version': prayer.version},
  );

  @override
  Future<List<OfficeVisit>> visits() async => [
    for (final item in await _list(_visits)) OfficeVisit.fromJson(item),
  ];

  @override
  Future<HomeAddress> visitAddress(String visitId) async =>
      HomeAddress.fromJson(await _api.get('$_visits/$visitId/address'));

  @override
  Future<void> chooseVisitor(OfficeVisit visit, String code) =>
      _api.put<Object?>('$_visits/${visit.id}/visitor', {
        'code': code,
        'version': visit.version,
      });

  @override
  Future<void> closeVisit(OfficeVisit visit, {required bool done}) =>
      _api.post<Object?>('$_visits/${visit.id}/end', {
        'done': done,
        'version': visit.version,
      });
}
