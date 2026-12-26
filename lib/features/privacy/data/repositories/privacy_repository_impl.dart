import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/own_data.dart';
import '../../domain/entities/privacy.dart';
import '../../domain/repositories/privacy_repository.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  const PrivacyRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Policy> policy() async =>
      Policy.fromJson(await _api.get('/api/v1/privacy/policy'));

  @override
  Future<Privacy> privacy() async =>
      Privacy.fromJson(await _api.get('/api/v1/me/privacy'));

  @override
  Future<void> decide(
    Purpose purpose, {
    required bool granted,
    required int? policyVersion,
  }) => _api.put<Map<String, dynamic>>('/api/v1/me/privacy/${purpose.code}', {
    'granted': granted,
    'policyVersion': policyVersion,
  });

  @override
  Future<OwnData> ownData() async =>
      OwnData.fromJson(await _api.get('/api/v1/me/data'));

  @override
  Future<PersonalData?> save(PersonalData data) async => OwnData.fromJson(
    await _api.put('/api/v1/me/data', {
      'phone': data.phone,
      'neighborhood': data.neighborhood,
      'address': data.address,
      'about': data.about,
      'birthDate': switch (data.birthDate) {
        final day? => toIsoDay(day),
        null => null,
      },
    }),
  ).personal;

  @override
  Future<OfficialRecord?> updateRecord({
    required String? neighborhood,
    required String? occupation,
    required int version,
  }) async => OwnData.fromJson(
    await _api.put('/api/v1/me/record', {
      'neighborhood': neighborhood,
      'occupation': occupation,
      'version': version,
    }),
  ).official;

  @override
  Future<void> ask(RequestKind kind, String message) =>
      _api.post<Map<String, dynamic>>('/api/v1/me/data-requests', {
        'kind': kind.code,
        'message': message,
      });
}
