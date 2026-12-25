import '../entities/own_data.dart';
import '../entities/privacy.dart';

abstract interface class PrivacyRepository {
  Future<Policy> policy();

  Future<Privacy> privacy();

  /// [policyVersion] is the one the person could read when they decided.
  Future<void> decide(
    Purpose purpose, {
    required bool granted,
    required int? policyVersion,
  });

  Future<OwnData> ownData();

  /// Answers with the data as they were kept.
  Future<PersonalData?> save(PersonalData data);

  Future<void> ask(RequestKind kind, String message);
}
