import '../entities/family.dart';

abstract interface class FamilyRepository {
  Future<Family> read();

  Future<void> propose(String code, TieKind kind);

  Future<void> answerRelative(String id, {required bool accepted});

  Future<void> endRelative(String id);

  Future<void> openHome(String name);

  Future<void> invite(String code);

  Future<void> answerInvitation(String id, {required bool accepted});

  Future<void> bring(String minorId);

  /// The caller, a minor they brought or an invitation they sent.
  Future<void> removeFromHome(String residentId);

  Future<void> declareMinor(MinorDraft draft);

  Future<void> withdrawMinor(String id);
}
