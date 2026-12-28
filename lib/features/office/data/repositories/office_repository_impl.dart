import '../../../../core/network/api_client.dart';
import '../../domain/entities/office_person.dart';
import '../../domain/entities/office_report.dart';
import '../../domain/entities/office_work.dart';
import '../../domain/repositories/office_repository.dart';

class OfficeRepositoryImpl implements OfficeRepository {
  const OfficeRepositoryImpl(this._api);

  static const _admin = '/api/v1/admin';
  static const _reports = '$_admin/reports';
  static const _accounts = '$_admin/accounts';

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
}
