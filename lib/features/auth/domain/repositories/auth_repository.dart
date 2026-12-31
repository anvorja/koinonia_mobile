import '../entities/account.dart';

abstract interface class AuthRepository {
  Future<bool> hasSession();

  /// Returns false when the person closed the sign in page.
  Future<bool> signIn({bool secondFactor = false});

  Future<void> signOut();

  /// Signs them out without opening any page: nobody asked for it.
  Future<void> expel();

  /// Everything open is closed first, on every device. Then the provider asks
  /// for the new password: the app never sees it. Returns false when the person
  /// closed that page, and then they are signed out.
  Future<bool> changePassword();

  /// The one this person signs in with; null when it is not known.
  Future<String?> email();

  Future<Account> fetchAccount();
}
