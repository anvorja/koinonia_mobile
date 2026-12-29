import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../../visits/domain/entities/visit.dart';
import '../../domain/entities/care.dart';
import '../../domain/repositories/care_repository.dart';

class CareRepositoryImpl implements CareRepository {
  const CareRepositoryImpl(this._api);

  static const _own = '/api/v1/me/care';
  static const _going = '/api/v1/me/care-visits';
  static const _desk = '/api/v1/admin/care';
  static const _incidents = '/api/v1/admin/care-incidents';

  final ApiClient _api;

  Future<void> _post(String path, [Map<String, Object?> body = const {}]) =>
      _api.post<Object?>(path, body);

  @override
  Future<OwnCare?> own() async {
    final json = await _api.get<Map<String, dynamic>>(_own);
    return switch (json['care']) {
      final Map<String, dynamic> care => OwnCare.fromJson(care),
      _ => null,
    };
  }

  @override
  Future<void> ask(Set<Help> help) => _api.put<Object?>(_own, {
    'help': [for (final each in help) each.code],
  });

  @override
  Future<void> withdraw() => _api.delete(_own);

  @override
  Future<void> answer(String visitId, {required bool accepted}) =>
      _post('$_own/visits/$visitId/answer', {'accepted': accepted});

  @override
  Future<void> report(String caseId, String text, {String? aboutId}) => _post(
    '/api/v1/me/care-incidents',
    {'caseId': caseId, 'aboutId': aboutId, 'text': text},
  );

  @override
  Future<List<AssignedCare>> assigned() async => [
    for (final item in await _api.get<List<dynamic>>(_going))
      AssignedCare.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<HomeAddress> address(String visitId) async =>
      HomeAddress.fromJson(await _api.get('$_going/$visitId/address'));

  @override
  Future<void> finish(String visitId) => _post('$_going/$visitId/end');

  @override
  Future<void> cannotGo(String visitId) => _api.delete('$_going/$visitId');

  @override
  Future<CareDesk> desk() async =>
      CareDesk.fromJson(await _api.get<Map<String, dynamic>>(_desk));

  @override
  Future<void> give(CareCase care, {String? accountId}) => _api.put<Object?>(
    '$_desk/${care.id}/responsible',
    {'accountId': accountId, 'version': care.version},
  );

  @override
  Future<String?> phone(CareCase care) async =>
      (await _api.get<Map<String, dynamic>>('$_desk/${care.id}/phone'))['phone']
          as String?;

  @override
  Future<void> propose(
    CareCase care,
    DateTime day,
    String at,
    Set<String> companions,
  ) => _post('$_desk/${care.id}/visits', {
    'day': toIsoDay(day),
    'at': at,
    'companions': [...companions],
    'version': care.version,
  });

  @override
  Future<void> acceptFor(CareCase care, CareVisit visit) =>
      _post('$_desk/${care.id}/visits/${visit.id}/acceptance');

  @override
  Future<void> cancel(CareCase care, CareVisit visit) =>
      _post('$_desk/${care.id}/visits/${visit.id}/cancellation');

  @override
  Future<void> talked(CareCase care) =>
      _post('$_desk/${care.id}/talk', {'version': care.version});

  @override
  Future<void> close(CareCase care) =>
      _post('$_desk/${care.id}/end', {'version': care.version});

  @override
  Future<List<CareIncident>> incidents() async => [
    for (final item in await _api.get<List<dynamic>>(_incidents))
      CareIncident.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> review(CareIncident incident, String outcome) =>
      _post('$_incidents/${incident.id}/review', {'outcome': outcome});
}
