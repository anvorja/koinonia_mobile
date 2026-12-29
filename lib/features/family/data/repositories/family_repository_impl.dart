import '../../../../core/network/api_client.dart';
import '../../domain/entities/family.dart';
import '../../domain/repositories/family_repository.dart';

class FamilyRepositoryImpl implements FamilyRepository {
  const FamilyRepositoryImpl(this._api);

  static const _own = '/api/v1/me/family';

  final ApiClient _api;

  Future<void> _post(String path, Map<String, Object?> body) =>
      _api.post<Object?>('$_own$path', body);

  @override
  Future<Family> read() async =>
      Family.fromJson(await _api.get<Map<String, dynamic>>(_own));

  @override
  Future<void> propose(String code, TieKind kind) =>
      _post('/relatives', {'code': code, 'kind': kind.code});

  @override
  Future<void> answerRelative(String id, {required bool accepted}) =>
      _post('/relatives/$id/answer', {'accepted': accepted});

  @override
  Future<void> endRelative(String id) => _api.delete('$_own/relatives/$id');

  @override
  Future<void> correctRelative(String id, TieKind kind) =>
      _post('/relatives/$id/correction', {'kind': kind.code});

  @override
  Future<void> answerCorrection(String id, {required bool accepted}) =>
      _post('/relatives/$id/correction/answer', {'accepted': accepted});

  @override
  Future<void> deletePast(String id) => _api.delete('$_own/history/$id');

  @override
  Future<void> renameHome(String name) =>
      _api.put<Object?>('$_own/home', {'name': name});

  @override
  Future<void> openHome(String name) => _post('/home', {'name': name});

  @override
  Future<void> invite(String code) =>
      _post('/home/invitations', {'code': code});

  @override
  Future<void> answerInvitation(String id, {required bool accepted}) =>
      _post('/home/invitations/$id/answer', {'accepted': accepted});

  @override
  Future<void> bring(String minorId) =>
      _post('/home/minors', {'minorId': minorId});

  @override
  Future<void> removeFromHome(String residentId) =>
      _api.delete('$_own/home/members/$residentId');

  @override
  Future<void> declareMinor(MinorDraft draft) =>
      _post('/minors', draft.toJson());

  @override
  Future<void> withdrawMinor(String id) => _api.delete('$_own/minors/$id');
}
