import '../../../privacy/domain/entities/community_person.dart';
import '../entities/safety_report.dart';

abstract interface class SafetyRepository {
  /// Fails the same way when the person does not exist and when they are apart.
  Future<CommunityPerson> person(String id);

  Future<List<SafetyReport>> reports();

  Future<void> report(NewReport report);

  Future<List<BlockedPerson>> blocked();

  Future<void> block(String accountId);

  Future<void> unblock(String accountId);
}
