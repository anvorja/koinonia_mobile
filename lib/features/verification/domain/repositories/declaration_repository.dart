import '../entities/declaration.dart';

abstract interface class DeclarationRepository {
  /// Null when the person has not sent any.
  Future<SentDeclaration?> own();

  /// Also corrects the one that was sent before.
  Future<void> send(Declaration declaration);

  Future<void> withdraw();
}
