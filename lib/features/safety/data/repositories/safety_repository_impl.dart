import '../../../../core/network/api_client.dart';
import '../../../privacy/domain/entities/community_person.dart';
import '../../domain/entities/safety_report.dart';
import '../../domain/repositories/safety_repository.dart';

class SafetyRepositoryImpl implements SafetyRepository {
  const SafetyRepositoryImpl(this._api);

  static const _path = '/api/v1/safety';

  final ApiClient _api;

  @override
  Future<CommunityPerson> person(String id) async => CommunityPerson.fromJson(
    await _api.get('/api/v1/community/people/${Uri.encodeComponent(id)}'),
  );

  @override
  Future<List<SafetyReport>> reports() async => [
    for (final item in await _api.get<List<dynamic>>('$_path/reports'))
      SafetyReport.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> report(NewReport report) =>
      _api.post<Map<String, dynamic>>('$_path/reports', {
        'category': report.category.code,
        'description': report.description,
        'person': report.person,
        'accountId': report.accountId,
        'talentId': report.talentId,
        'avoid': report.avoid.code,
      });

  @override
  Future<List<BlockedPerson>> blocked() async => [
    for (final item in await _api.get<List<dynamic>>('$_path/blocks'))
      BlockedPerson.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> block(String accountId) =>
      _api.put<Object?>('$_path/blocks/$accountId', const <String, Object?>{});

  @override
  Future<void> unblock(String accountId) =>
      _api.delete('$_path/blocks/$accountId');
}
