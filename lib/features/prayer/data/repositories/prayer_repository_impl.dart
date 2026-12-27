import '../../../../core/network/api_client.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/repositories/prayer_repository.dart';

class PrayerRepositoryImpl implements PrayerRepository {
  const PrayerRepositoryImpl(this._api);

  static const _board = '/api/v1/community/prayers';
  static const _own = '/api/v1/me/prayers';

  final ApiClient _api;

  @override
  Future<PrayerBoard> board() async {
    final json = await _api.get<Map<String, dynamic>>(_board);
    return PrayerBoard(
      prayers: [
        for (final item in json['prayers'] as List<dynamic>)
          SharedPrayer.fromJson(item as Map<String, dynamic>),
      ],
      reminded: json['reminded'] == true,
    );
  }

  @override
  Future<void> keep(String id, {required bool saved}) => saved
      ? _api.put<Object?>('$_board/$id/saved', const <String, Object?>{})
      : _api.delete('$_board/$id/saved');

  @override
  Future<void> flag(String id) =>
      _api.post<Object?>('$_board/$id/flag', const <String, Object?>{});

  @override
  Future<void> remind({required bool wanted}) =>
      _api.put<Object?>('/api/v1/me/prayer-reminder', {'wanted': wanted});

  @override
  Future<List<OwnPrayer>> own() async => [
    for (final item in await _api.get<List<dynamic>>(_own))
      OwnPrayer.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<List<PrayerGroup>> groups() async => [
    for (final item in await _api.get<List<dynamic>>(
      '/api/v1/me/prayer-groups',
    ))
      PrayerGroup.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> save(PrayerDraft draft, {OwnPrayer? before}) => before == null
      ? _api.post<Object?>(_own, draft.toJson())
      : _api.put<Object?>('$_own/${before.id}', {
          ...draft.toJson(),
          'version': before.version,
        });

  @override
  Future<void> renew(OwnPrayer prayer) => _api.post<Object?>(
    '$_own/${prayer.id}/renewal',
    {'version': prayer.version},
  );

  @override
  Future<void> end(OwnPrayer prayer) =>
      _api.post<Object?>('$_own/${prayer.id}/end', {'version': prayer.version});

  @override
  Future<void> delete(String id) => _api.delete('$_own/$id');
}
