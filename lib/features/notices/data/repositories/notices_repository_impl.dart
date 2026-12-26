import '../../../../core/network/api_client.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._api);

  static const _notices = '/api/v1/me/notices';

  final ApiClient _api;

  @override
  Future<Inbox> inbox() async => Inbox.fromJson(await _api.get(_notices));

  @override
  Future<void> markRead(DateTime until) => _api.put<Object?>('$_notices/read', {
    'until': until.toUtc().toIso8601String(),
  });
}
