import '../../../../core/network/api_client.dart';
import '../../domain/entities/market.dart';
import '../../domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  const MarketRepositoryImpl(this._api);

  static const _ads = '/api/v1/me/ads';
  static const _office = '/api/v1/admin/market';

  final ApiClient _api;

  Future<void> _post(String path, Map<String, Object?> body) =>
      _api.post<Object?>(path, body);

  @override
  Future<Market> all() async =>
      Market.fromJson(await _api.get('/api/v1/community/market'));

  @override
  Future<void> save(AdDetails details, {OwnAd? known}) => known == null
      ? _post(_ads, details.toJson())
      : _api.put<Object?>('$_ads/${known.id}', {
          ...details.toJson(),
          'version': known.version,
        });

  @override
  Future<void> confirm(OwnAd ad) =>
      _post('$_ads/${ad.id}/confirm', {'version': ad.version});

  @override
  Future<void> close(OwnAd ad) =>
      _post('$_ads/${ad.id}/close', {'version': ad.version});

  @override
  Future<List<ReceivedApplication>> received(String adId) async => [
    for (final each in await _api.get<List<dynamic>>(
      '$_ads/$adId/applications',
    ))
      ReceivedApplication.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<void> answer(
    String applicationId,
    String? reply, {
    required bool chosen,
  }) => _post('/api/v1/me/received-applications/$applicationId/answer', {
    'chosen': chosen,
    'reply': reply,
  });

  @override
  Future<void> apply(
    String jobId,
    String message, {
    required bool sharesPhone,
  }) => _post('/api/v1/community/jobs/$jobId/applications', {
    'message': message,
    'sharesPhone': sharesPhone,
  });

  @override
  Future<void> withdraw(String applicationId) =>
      _api.delete('/api/v1/me/applications/$applicationId');

  @override
  Future<List<ReviewedAd>> board() async => [
    for (final each in await _api.get<List<dynamic>>(_office))
      ReviewedAd.fromJson(each as Map<String, dynamic>),
  ];

  Future<void> _decide(ReviewedAd reviewed, {String? reason}) => _post(
    '$_office/ads/${reviewed.ad.id}/decision',
    {'publish': reason == null, 'reason': reason, 'version': reviewed.version},
  );

  @override
  Future<void> publish(ReviewedAd reviewed) => _decide(reviewed);

  @override
  Future<void> refuse(ReviewedAd reviewed, String reason) =>
      _decide(reviewed, reason: reason);

  @override
  Future<void> takeDown(String adId, String reason) =>
      _post('$_office/ads/$adId/removal', {'reason': reason});
}
