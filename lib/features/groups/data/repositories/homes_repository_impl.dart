import '../../../../core/network/api_client.dart';
import '../../domain/entities/home_offer.dart';
import '../../domain/repositories/homes_repository.dart';

class HomesRepositoryImpl implements HomesRepository {
  const HomesRepositoryImpl(this._api);

  static const _own = '/api/v1/me/home-offer';
  static const _desk = '/api/v1/admin/home-offers';

  final ApiClient _api;

  @override
  Future<OwnHome> own() async =>
      OwnHome.fromJson(await _api.get<Map<String, dynamic>>(_own));

  @override
  Future<void> offer(HomeTerms terms, HomeOffer? before) =>
      _api.put<Object?>(_own, {
        ...terms.toJson(),
        // The form does not send anything without it.
        'othersAgree': true,
        'version': before?.version,
      });

  @override
  Future<void> pause(HomeOffer offer, {required bool stop}) =>
      _api.post<Object?>('$_own/${stop ? 'pause' : 'resumption'}', {
        'version': offer.version,
      });

  @override
  Future<void> withdraw() => _api.delete(_own);

  @override
  Future<HomeDesk> desk() async =>
      HomeDesk.fromJson(await _api.get<Map<String, dynamic>>(_desk));

  @override
  Future<void> approve(OfferedHome home) => _api.post<Object?>(
    '$_desk/${home.id}/approval',
    {'version': home.offer.version},
  );

  @override
  Future<void> giveBack(OfferedHome home, String reason) => _api.post<Object?>(
    '$_desk/${home.id}/return',
    {'reason': reason, 'version': home.offer.version},
  );
}
