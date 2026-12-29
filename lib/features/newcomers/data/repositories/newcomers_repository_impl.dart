import '../../../../core/network/api_client.dart';
import '../../domain/entities/newcomer.dart';
import '../../domain/repositories/newcomers_repository.dart';

class NewcomersRepositoryImpl implements NewcomersRepository {
  const NewcomersRepositoryImpl(this._api);

  static const _own = '/api/v1/me/company';
  static const _desk = '/api/v1/admin/newcomers';

  final ApiClient _api;

  @override
  Future<Company?> own() async {
    final json = await _api.get<Map<String, dynamic>>(_own);
    return switch (json['company']) {
      final Map<String, dynamic> company => Company.fromJson(company),
      _ => null,
    };
  }

  @override
  Future<void> ask(Reach reach, String message, {required bool adult}) =>
      _api.put<Object?>(_own, {
        ..._body(reach),
        'message': message,
        'adult': adult,
      });

  @override
  Future<void> leave() => _api.delete(_own);

  @override
  Future<NewcomerDesk> desk() async =>
      NewcomerDesk.fromJson(await _api.get<Map<String, dynamic>>(_desk));

  @override
  Future<void> register(String name, Reach reach, {required bool allowed}) =>
      _api.post<Object?>(_desk, {
        'name': name,
        ..._body(reach),
        'allowed': allowed,
      });

  @override
  Future<void> give(Newcomer person, {String? companion}) => _api.put<Object?>(
    '$_desk/${person.id}/companion',
    {'accountId': companion, 'version': person.version},
  );

  @override
  Future<void> release(Newcomer person) => _api.post<Object?>(
    '$_desk/${person.id}/release',
    {'version': person.version},
  );

  @override
  Future<void> contacted(Newcomer person, String nextStep) =>
      _api.post<Object?>('$_desk/${person.id}/contact', {
        'nextStep': nextStep,
        'version': person.version,
      });

  @override
  Future<void> end(Newcomer person) => _api.post<Object?>(
    '$_desk/${person.id}/end',
    {'version': person.version},
  );

  static Map<String, Object?> _body(Reach reach) => {
    'channel': reach.channel.code,
    'phone': reach.phone,
    'interests': [for (final each in reach.interests) each.code],
  };
}
