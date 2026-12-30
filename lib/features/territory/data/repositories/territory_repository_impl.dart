import '../../../../core/network/api_client.dart';
import '../../domain/entities/territory.dart';
import '../../domain/repositories/territory_repository.dart';

class TerritoryRepositoryImpl implements TerritoryRepository {
  const TerritoryRepositoryImpl(this._api);

  static const _interest = '/api/v1/me/group-interest';

  final ApiClient _api;

  @override
  Future<List<String>> areas() async {
    final found = await _api.get<Map<String, dynamic>>('/api/v1/areas');
    return [
      for (final item in found['areas'] as List<dynamic>)
        (item as Map<String, dynamic>)['name'] as String,
    ];
  }

  @override
  Future<GroupInterest> interest() async {
    final found = await _api.get<Map<String, dynamic>>(_interest);
    final since = found['since'] as String?;
    if (since == null) return const GroupInterest();
    return GroupInterest(
      since: DateTime.parse(since),
      near: found['near'] == true,
      stepFree: found['stepFree'] == true,
      area: OwnArea.fromJson(
        await _api.get<Map<String, dynamic>>('/api/v1/me/area'),
      ),
    );
  }

  @override
  Future<void> want({required bool near, required bool stepFree}) =>
      _api.put<Object?>(_interest, {'near': near, 'stepFree': stepFree});

  @override
  Future<void> stopWanting() => _api.delete(_interest);

  @override
  Future<TerritorialSummary> summary() async => TerritorialSummary.fromJson(
    await _api.get<Map<String, dynamic>>('/api/v1/admin/territorial-summary'),
  );

  @override
  Future<Distribution> distribution() async => Distribution.fromJson(
    await _api.get<Map<String, dynamic>>('/api/v1/admin/community-by-comuna'),
  );
}
