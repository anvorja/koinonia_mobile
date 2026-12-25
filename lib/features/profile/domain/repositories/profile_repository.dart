import '../../../auth/domain/entities/account.dart';

abstract interface class ProfileRepository {
  Future<Account> rename(String displayName);

  /// The account comes back verified when the code is good.
  Future<Account> acceptInvitation(String code);
}
