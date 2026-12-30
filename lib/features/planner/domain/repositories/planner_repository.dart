import '../entities/group_plan.dart';

abstract interface class PlannerRepository {
  /// Nothing is kept: each search is made again.
  Future<GroupPlan> plan(PlanSearch search);

  /// Who offered the home is asked first.
  Future<void> prepare(
    ChosenHome home,
    PlanSearch search, {
    required String name,
    required String leaderCode,
  });

  /// How many heard about that group; null when they are few.
  Future<int?> tell(String groupId);

  /// Asks the whole community for homes in [area].
  Future<void> callForHomes(String area);

  /// Neighbourhoods where the church looks for homes now.
  Future<List<String>> openCalls();
}
