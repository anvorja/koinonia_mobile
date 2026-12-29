import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/sharing.dart';
import '../../domain/repositories/sharing_repository.dart';

class SharingRepositoryImpl implements SharingRepository {
  const SharingRepositoryImpl(this._api);

  static const _me = '/api/v1/me';
  static const _admin = '/api/v1/admin';

  final ApiClient _api;

  Future<void> _post(String path, [Map<String, Object?> body = const {}]) =>
      _api.post<Object?>(path, body);

  @override
  Future<Catalogue> catalogue() async =>
      Catalogue.fromJson(await _api.get('/api/v1/community/sharing'));

  @override
  Future<OwnSharing> own() async =>
      OwnSharing.fromJson(await _api.get('$_me/sharing'));

  @override
  Future<void> give(String title, String details, {MedicineOffer? medicine}) =>
      _post('$_me/gifts', {
        'title': title,
        'details': details,
        'medicine': switch (medicine) {
          null => null,
          (:final expiresOn, :final prescription, :final fit) => {
            'expiresOn': expiresOn == null ? null : toIsoDay(expiresOn),
            'prescription': prescription,
            'fit': fit,
          },
        },
      });

  @override
  Future<void> withdrawGift(String id) => _api.delete('$_me/gifts/$id');

  @override
  Future<void> askFor(String giftId) =>
      _post('$_me/needs', {'giftId': giftId, 'what': null, 'medicine': false});

  @override
  Future<void> ask(String what, {required bool medicine}) =>
      _post('$_me/needs', {'giftId': null, 'what': what, 'medicine': medicine});

  @override
  Future<void> withdrawNeed(String id) => _api.delete('$_me/needs/$id');

  @override
  Future<void> received(String needId) =>
      _post('$_me/needs/$needId/confirmation');

  @override
  Future<void> lend(
    String title,
    String details,
    String conditions, {
    OwnThing? thing,
  }) {
    final body = {'title': title, 'details': details, 'conditions': conditions};
    return thing == null
        ? _post('$_me/things', body)
        : _api.put<Object?>('$_me/things/${thing.id}', {
            ...body,
            'version': thing.version,
          });
  }

  @override
  Future<void> withdrawThing(String id) => _api.delete('$_me/things/$id');

  @override
  Future<void> borrow(
    String thingId,
    DateTime first,
    DateTime last,
    String message,
    String phone,
  ) => _post('$_me/things/$thingId/loans', {
    'firstDay': toIsoDay(first),
    'lastDay': toIsoDay(last),
    'message': message,
    'phone': phone,
  });

  @override
  Future<void> answerLoan(String id, {required bool accepted, String? phone}) =>
      _post('$_me/loans/$id/answer', {'accepted': accepted, 'phone': phone});

  @override
  Future<void> cancelLoan(String id) => _api.delete('$_me/loans/$id');

  @override
  Future<void> confirmLoan(String id, {required bool back}) =>
      _post('$_me/loans/$id/confirmation', {'back': back});

  @override
  Future<void> tellTrouble(String loanId, String text) =>
      _post('$_me/loans/$loanId/problem', {'text': text});

  @override
  Future<MedicinesToCheck> medicines() async =>
      medicinesFromJson(await _api.get('$_me/medicines'));

  @override
  Future<void> approveMedicine(String id, {required bool prescription}) =>
      _post('$_me/medicines/$id/check', {
        'good': true,
        'prescription': prescription,
      });

  @override
  Future<void> refuseMedicine(String id, String reason) =>
      _post('$_me/medicines/$id/check', {'good': false, 'reason': reason});

  @override
  Future<SharingDesk> desk() async =>
      SharingDesk.fromJson(await _api.get('$_admin/sharing'));

  @override
  Future<void> publishGift(OfferedGift gift) =>
      _post('$_admin/gifts/${gift.id}/publication', {'version': gift.version});

  @override
  Future<void> returnGift(OfferedGift gift, String reason) => _post(
    '$_admin/gifts/${gift.id}/return',
    {'reason': reason, 'version': gift.version},
  );

  @override
  Future<void> arrived(OfferedGift gift) =>
      _post('$_admin/gifts/${gift.id}/arrival', {'version': gift.version});

  @override
  Future<void> publishThing(OfferedThing thing) => _post(
    '$_admin/things/${thing.id}/publication',
    {'version': thing.version},
  );

  @override
  Future<void> returnThing(OfferedThing thing, String reason) => _post(
    '$_admin/things/${thing.id}/return',
    {'reason': reason, 'version': thing.version},
  );

  @override
  Future<void> assign(AskedNeed need, String giftId) => _post(
    '$_admin/needs/${need.id}/gift',
    {'giftId': giftId, 'version': need.version},
  );

  @override
  Future<void> release(AskedNeed need) =>
      _post('$_admin/needs/${need.id}/release', {'version': need.version});

  @override
  Future<void> hand(AskedNeed need, {required bool prescriptionSeen}) => _post(
    '$_admin/needs/${need.id}/handover',
    {'prescriptionSeen': prescriptionSeen, 'version': need.version},
  );

  @override
  Future<void> decline(AskedNeed need, String reason) => _post(
    '$_admin/needs/${need.id}/rejection',
    {'reason': reason, 'version': need.version},
  );

  @override
  Future<void> review(
    LoanProblem problem,
    String outcome, {
    required bool ended,
  }) => _post('$_admin/loan-problems/${problem.id}/review', {
    'outcome': outcome,
    'ended': ended,
  });
}
