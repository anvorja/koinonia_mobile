import '../../../../core/network/api_client.dart';
import '../../domain/entities/group_plan.dart';
import '../../domain/repositories/planner_repository.dart';

class PlannerRepositoryImpl implements PlannerRepository {
  const PlannerRepositoryImpl(this._api);

  static const _plans = '/api/v1/admin/group-plans';

  final ApiClient _api;

  @override
  Future<GroupPlan> plan(PlanSearch search) async => GroupPlan.fromJson(
    await _api.post<Map<String, dynamic>>(_plans, {
      ...search.slot,
      'goal': search.goal.code,
    }),
  );

  @override
  Future<void> prepare(
    ChosenHome home,
    PlanSearch search, {
    required String name,
    required String leaderCode,
  }) => _api.post<Object?>('$_plans/homes/${home.offerId}', {
    ...search.slot,
    'name': name,
    'leaderCode': leaderCode,
  });

  @override
  Future<int?> tell(String groupId) async =>
      (await _api.post<Map<String, dynamic>>(
            '$_plans/groups/$groupId/notice',
            const {},
          ))['people']
          as int?;

  @override
  Future<void> callForHomes(String area) =>
      _api.post<Object?>('/api/v1/admin/home-calls', {'area': area});

  @override
  Future<List<String>> openCalls() async => [
    for (final area in await _api.get<List<dynamic>>(
      '/api/v1/community/home-calls',
    ))
      area as String,
  ];
}
