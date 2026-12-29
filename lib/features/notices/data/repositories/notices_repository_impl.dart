import '../../../../core/network/api_client.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_choice.dart';
import '../../domain/repositories/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._api);

  static const _notices = '/api/v1/me/notices';
  static const _choices = '/api/v1/me/notice-choices';

  final ApiClient _api;

  @override
  Future<Inbox> inbox() async => Inbox.fromJson(await _api.get(_notices));

  @override
  Future<void> markRead(DateTime until) => _api.put<Object?>('$_notices/read', {
    'until': until.toUtc().toIso8601String(),
  });

  @override
  Future<List<NoticeChoice>> choices() async => [
    for (final item in await _api.get<List<dynamic>>(_choices))
      NoticeChoice.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> choose(String topic, {required bool on}) =>
      _api.put<Object?>('$_choices/$topic', {'on': on});
}
