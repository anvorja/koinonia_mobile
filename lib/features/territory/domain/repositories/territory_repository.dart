import '../entities/territory.dart';

abstract interface class TerritoryRepository {
  /// Official names, in alphabetical order.
  Future<List<String>> areas();

  Future<GroupInterest> interest();

  Future<void> want();

  Future<void> stopWanting();

  Future<TerritorialSummary> summary();

  Future<Distribution> distribution();
}
