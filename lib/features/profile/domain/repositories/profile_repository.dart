import '../../../auth/domain/entities/account.dart';

abstract interface class ProfileRepository {
  Future<Account> rename(String displayName);
}
