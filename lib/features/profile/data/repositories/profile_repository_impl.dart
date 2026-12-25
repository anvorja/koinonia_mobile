import '../../../../core/network/api_client.dart';
import '../../../auth/domain/entities/account.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Account> rename(String displayName) async => Account.fromJson(
    await _api.patch<Map<String, dynamic>>('/api/v1/me/profile', {
      'displayName': displayName,
    }),
  );

  @override
  Future<Account> acceptInvitation(String code) async => Account.fromJson(
    await _api.post<Map<String, dynamic>>('/api/v1/me/invitation', {
      'code': code,
    }),
  );
}
