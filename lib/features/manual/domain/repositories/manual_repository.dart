import '../entities/chapter.dart';

abstract interface class ManualRepository {
  /// Only the chapters for the roles of who asks.
  Future<List<Chapter>> chapters();
}
