import '../entities/account.dart';

abstract interface class AuthRepository {
  Future<bool> hasSession();

  /// Returns false when the person closed the sign in page.
  Future<bool> signIn({bool secondFactor = false});

  Future<void> signOut();

  /// The one this person signs in with; null when it is not known.
  Future<String?> email();

  Future<Account> fetchAccount();
}
