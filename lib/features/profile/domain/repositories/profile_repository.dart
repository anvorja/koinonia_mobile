import '../../../auth/domain/entities/account.dart';

abstract interface class ProfileRepository {
  Future<Account> rename(String displayName);

  /// The account comes back verified when the code is good.
  Future<Account> acceptInvitation(String code);

  /// It stops at once and is erased later. [word] confirms it.
  Future<void> closeAccount(String word);

  /// Only while it has not been erased.
  Future<void> recoverAccount();
}
