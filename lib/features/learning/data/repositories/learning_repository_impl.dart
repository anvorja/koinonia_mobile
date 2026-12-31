import '../../../../core/network/api_client.dart';
import '../../domain/entities/learning.dart';
import '../../domain/repositories/learning_repository.dart';

class LearningRepositoryImpl implements LearningRepository {
  const LearningRepositoryImpl(this._api);

  static const _workshops = '/api/v1/me/workshops';
  static const _mentorings = '/api/v1/me/mentorings';
  static const _mentor = '/api/v1/me/mentor';
  static const _office = '/api/v1/admin/learning';

  final ApiClient _api;

  Future<void> _post(String path, [Map<String, Object?> body = const {}]) =>
      _api.post<Object?>(path, body);

  @override
  Future<Learning> all() async =>
      Learning.fromJson(await _api.get('/api/v1/community/learning'));

  @override
  Future<void> saveWorkshop(WorkshopDetails details, {Workshop? known}) {
    final body = {
      'title': details.title,
      'about': details.about,
      'place': details.place,
      'startsAt': details.startsAt,
      'endsAt': details.endsAt,
      'capacity': details.capacity,
      'minors': details.minors,
      'version': known?.version ?? 0,
    };
    return known == null
        ? _post(_workshops, body)
        : _api.put<Object?>('$_workshops/${known.id}', body);
  }

  @override
  Future<void> cancelWorkshop(Workshop workshop, String reason) => _post(
    '$_workshops/${workshop.id}/cancel',
    {'reason': reason, 'version': workshop.version},
  );

  @override
  Future<void> signUp(String workshopId, {String? minorId}) =>
      _post('$_workshops/$workshopId/seats', {'minorId': minorId});

  @override
  Future<void> leave(String workshopId, String seatId) =>
      _api.delete('$_workshops/$workshopId/seats/$seatId');

  @override
  Future<List<Guest>> guests(
    String workshopId, {
    required bool byOffice,
  }) async => [
    for (final each in await _api.get<List<dynamic>>(
      '${byOffice ? '$_office/workshops' : _workshops}/$workshopId/guests',
    ))
      Guest.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<void> offerMentor(MentorDraft draft) => _api.put<Object?>(_mentor, {
    'areas': [for (final each in draft.areas) each.code],
    'about': draft.about,
    'places': draft.places,
    'minors': draft.minors,
  });

  @override
  Future<void> withdrawMentor() => _api.delete(_mentor);

  Map<String, Object?> _terms(Terms terms) => {
    'topic': terms.topic,
    'weeks': terms.weeks,
    'sharesPhone': terms.sharesPhone,
  };

  @override
  Future<void> ask(String mentorId, Terms terms, {String? minorId}) => _post(
    '/api/v1/community/mentors/$mentorId/requests',
    {..._terms(terms), 'minorId': minorId},
  );

  @override
  Future<void> answer(Mentoring mentoring, Terms terms) => _post(
    '$_mentorings/${mentoring.id}/answer',
    {..._terms(terms), 'version': mentoring.version},
  );

  @override
  Future<void> close(Mentoring mentoring) => _post(
    '$_mentorings/${mentoring.id}/close',
    {'version': mentoring.version},
  );

  @override
  Future<LearningBoard> board() async =>
      LearningBoard.fromJson(await _api.get(_office));

  Future<void> _decide(Proposal proposal, {String? reason}) => _post(
    '$_office/${proposal.workshop == null ? 'mentors' : 'workshops'}'
    '/${proposal.id}/decision',
    {'publish': reason == null, 'reason': reason, 'version': proposal.version},
  );

  @override
  Future<void> publish(Proposal proposal) => _decide(proposal);

  @override
  Future<void> refuse(Proposal proposal, String reason) =>
      _decide(proposal, reason: reason);

  @override
  Future<void> stop(String mentoringId) =>
      _post('$_office/mentorings/$mentoringId/stop');

  @override
  Future<void> takeDownWorkshop(String id, String reason) =>
      _post('$_office/workshops/$id/removal', {'reason': reason});

  @override
  Future<void> takeDownMentor(String accountId, String reason) =>
      _post('$_office/mentors/$accountId/removal', {'reason': reason});
}
