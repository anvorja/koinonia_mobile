import '../../../../core/network/api_client.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/talent.dart';
import '../../domain/repositories/talents_repository.dart';

class TalentsRepositoryImpl implements TalentsRepository {
  const TalentsRepositoryImpl(this._api);

  static const _own = '/api/v1/me/talents';
  static const _contacts = '/api/v1/connections';

  final ApiClient _api;

  @override
  Future<OwnTalents> own() async {
    final json = await _api.get<Map<String, dynamic>>(_own);
    return OwnTalents(
      shown: json['shown'] == true,
      talents: [
        for (final item in json['talents'] as List<dynamic>)
          OwnTalent.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<void> save(TalentDraft draft, {OwnTalent? before}) => before == null
      ? _api.post<Object?>(_own, draft.toJson())
      : _api.put<Object?>('$_own/${before.id}', {
          ...draft.toJson(),
          'version': before.version,
        });

  @override
  Future<void> delete(String id) => _api.delete('$_own/$id');

  @override
  Future<void> askReview(String id) =>
      _api.post<Object?>('$_own/$id/review', const <String, Object?>{});

  @override
  Future<TalentPage> search(TalentFilters filters, String? after) async {
    final query = {
      'text': filters.text.trim(),
      'category': ?filters.category?.code,
      'kind': ?filters.kind?.code,
      'terms': ?filters.terms?.code,
      'neighborhood': filters.neighborhood.trim(),
      'after': ?after,
    }..removeWhere((_, value) => value.isEmpty);
    final json = await _api.get<Map<String, dynamic>>(
      Uri(
        path: '/api/v1/community/talents',
        queryParameters: query.isEmpty ? null : query,
      ).toString(),
    );
    return TalentPage(
      found: [
        for (final item in json['found'] as List<dynamic>)
          FoundTalent.fromJson(item as Map<String, dynamic>),
      ],
      next: json['next'] as String?,
    );
  }

  @override
  Future<List<Talent>> ofPerson(String accountId) async => [
    for (final item in await _api.get<List<dynamic>>(
      '/api/v1/community/people/${Uri.encodeComponent(accountId)}/talents',
    ))
      Talent.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<List<Contact>> contacts() async => [
    for (final item in await _api.get<List<dynamic>>(_contacts))
      Contact.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> ask({
    required String talentId,
    required String message,
    required bool sharePhone,
  }) => _api.post<Object?>(_contacts, {
    'talentId': talentId,
    'message': message,
    'sharePhone': sharePhone,
  });

  @override
  Future<void> answer(
    String contactId, {
    required bool accepted,
    required String text,
    required bool sharePhone,
  }) => _api.post<Object?>('$_contacts/$contactId/answer', {
    'accepted': accepted,
    'answer': text,
    'sharePhone': sharePhone,
  });

  @override
  Future<void> end(String contactId) => _api.delete('$_contacts/$contactId');

  @override
  Future<void> result(String contactId, {required bool? done}) =>
      _api.put<Object?>('$_contacts/$contactId/result', {'done': done});
}
