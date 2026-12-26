import '../../../../core/network/api_client.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visits_repository.dart';

class VisitsRepositoryImpl implements VisitsRepository {
  const VisitsRepositoryImpl(this._api);

  static const _own = '/api/v1/me/visit';
  static const _assigned = '/api/v1/me/assigned-visits';

  final ApiClient _api;

  @override
  Future<OwnVisit?> own() async => OwnVisit.fromJson(await _api.get(_own));

  @override
  Future<void> ask() => _api.post<Object?>(_own, const <String, Object?>{});

  @override
  Future<void> withdraw() => _api.delete(_own);

  @override
  Future<List<AssignedVisit>> assigned() async => [
    for (final item in await _api.get<List<dynamic>>(_assigned))
      AssignedVisit.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<HomeAddress> address(String visitId) async =>
      HomeAddress.fromJson(await _api.get('$_assigned/$visitId/address'));

  @override
  Future<void> finish(String visitId) =>
      _api.post<Object?>('$_assigned/$visitId/end', const <String, Object?>{});
}
