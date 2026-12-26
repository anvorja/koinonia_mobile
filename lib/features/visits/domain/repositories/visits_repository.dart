import '../entities/visit.dart';

abstract interface class VisitsRepository {
  Future<OwnVisit?> own();

  Future<void> ask();

  Future<void> withdraw();

  Future<List<AssignedVisit>> assigned();

  /// The server records each reading.
  Future<HomeAddress> address(String visitId);

  Future<void> finish(String visitId);
}
