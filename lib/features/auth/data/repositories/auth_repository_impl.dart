import '../../../../core/network/api_client.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/session_manager.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._session, this._api);

  final SessionManager _session;
  final ApiClient _api;

  @override
  Future<bool> hasSession() => _session.hasSession();

  @override
  Future<bool> signIn({bool secondFactor = false}) =>
      _session.signIn(secondFactor: secondFactor);

  @override
  Future<void> signOut() => _session.signOut();

  @override
  Future<void> expel() => _session.expel();

  @override
  Future<bool> changePassword() async {
    await _api.post<Object?>('/api/v1/me/sessions/closure', const {});
    return _session.changePassword();
  }

  @override
  Future<String?> email() => _session.email();

  @override
  Future<Account> fetchAccount() async =>
      Account.fromJson(await _api.get<Map<String, dynamic>>('/api/v1/me'));
}
