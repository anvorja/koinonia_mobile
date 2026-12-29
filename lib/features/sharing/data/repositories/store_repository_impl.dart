import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/sharing.dart';
import '../../domain/entities/store.dart';
import '../../domain/repositories/store_repository.dart';

class StoreRepositoryImpl implements StoreRepository {
  const StoreRepositoryImpl(this._api);

  static const _base = '/api/v1';
  static const _store = '$_base/store';

  final ApiClient _api;

  Future<void> _post(String path, Map<String, Object?> body) =>
      _api.post<Object?>(path, body);

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) read,
  ) async => [
    for (final each in await _api.get<List<dynamic>>(path))
      read(each as Map<String, dynamic>),
  ];

  static List<Map<String, Object?>> _lines(List<Wish> wishes) => [
    for (final (:lotId, :quantity) in wishes)
      {'lotId': lotId, 'quantity': quantity},
  ];

  @override
  Future<List<Wanted>> wanted() =>
      _list('$_base/supplies/wanted', Wanted.fromJson);

  @override
  Future<void> saveWanted(Category category, Level level, String note) =>
      _api.put<Object?>('$_base/admin/wanted', {
        'category': category.code,
        'level': level.code,
        'note': note,
      });

  @override
  Future<List<OwnOffer>> ownOffers() =>
      _list('$_base/me/supplies', OwnOffer.fromJson);

  @override
  Future<void> bring(Supply supply, {required bool fit}) =>
      _post('$_base/me/supplies', {...supply.toJson(), 'fit': fit});

  @override
  Future<void> withdraw(String offerId) =>
      _api.delete('$_base/me/supplies/$offerId');

  @override
  Future<StoreAccess> access() async =>
      StoreAccess.fromJson(await _api.get('$_base/me/store'));

  @override
  Future<Store> store() async => Store.fromJson(await _api.get(_store));

  @override
  Future<void> receive(Arrival arrival, {String? offerId}) => _post(
    offerId == null ? '$_store/lots' : '$_store/offers/$offerId/arrival',
    {
      ...arrival.supply.toJson(),
      'expiresOn': switch (arrival.expiresOn) {
        null => null,
        final day => toIsoDay(day),
      },
      'prescription': arrival.prescription,
      'fit': arrival.fit,
    },
  );

  @override
  Future<void> refuse(String offerId, String reason) =>
      _post('$_store/offers/$offerId/rejection', {'reason': reason});

  Future<void> _correct(Lot lot, String how, int quantity, String reason) =>
      _post('$_store/lots/${lot.id}/$how', {
        'quantity': quantity,
        'reason': reason,
        'version': lot.version,
      });

  @override
  Future<void> count(Lot lot, int quantity, String reason) =>
      _correct(lot, 'count', quantity, reason);

  @override
  Future<void> discard(Lot lot, int quantity, String reason) =>
      _correct(lot, 'discard', quantity, reason);

  @override
  Future<void> approve(String lotId, {required bool prescription}) => _post(
    '$_store/lots/$lotId/check',
    {'good': true, 'prescription': prescription},
  );

  @override
  Future<void> reject(String lotId, String reason) =>
      _post('$_store/lots/$lotId/check', {'good': false, 'reason': reason});

  @override
  Future<List<Movement>> movements(String lotId) =>
      _list('$_store/lots/$lotId/movements', Movement.fromJson);

  @override
  Future<List<Delivery>> deliveries() =>
      _list('$_store/deliveries', Delivery.fromJson);

  @override
  Future<void> deliverToInstitution(
    String institution,
    String recipient,
    String role,
    List<Wish> wishes,
  ) => _post('$_store/deliveries/institution', {
    'institution': institution,
    'recipient': recipient,
    'role': role,
    'lines': _lines(wishes),
  });

  @override
  Future<void> deliverWithin(String purpose, List<Wish> wishes) => _post(
    '$_store/deliveries/internal',
    {'purpose': purpose, 'lines': _lines(wishes)},
  );

  @override
  Future<List<Handover>> handovers() =>
      _list('$_store/handovers', Handover.fromJson);

  @override
  Future<void> hand(Handover handover, {required bool prescriptionSeen}) =>
      _post('$_store/handovers/${handover.needId}', {
        'prescriptionSeen': prescriptionSeen,
        'version': handover.version,
      });

  @override
  Future<void> prepare(AskedNeed need, List<Wish> wishes) => _post(
    '$_base/admin/needs/${need.id}/supplies',
    {'version': need.version, 'lines': _lines(wishes)},
  );

  @override
  Future<List<Kit>> kits() => _list('$_store/kits', Kit.fromJson);

  @override
  Future<void> saveKit(
    Kit? kit, {
    required String name,
    required int families,
    required List<Supply> supplies,
  }) async {
    final body = {
      'name': name,
      'families': families,
      'version': kit?.version ?? 0,
      'lines': [for (final each in supplies) each.toJson()],
    };
    if (kit == null) {
      await _post('$_base/admin/kits', body);
    } else {
      await _api.put<Object?>('$_base/admin/kits/${kit.id}', body);
    }
  }

  @override
  Future<void> deleteKit(String kitId) =>
      _api.delete('$_base/admin/kits/$kitId');

  @override
  Future<void> askForKit(String kitId) =>
      _post('$_base/admin/kits/$kitId/request', const {});

  @override
  Future<List<Wish>> pickKit(String kitId, int families) => _list(
    '$_store/kits/$kitId/pick?families=$families',
    (json) =>
        (lotId: json['lotId'] as String, quantity: json['quantity'] as int),
  );
}
