import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/volunteering.dart';
import '../../domain/repositories/volunteers_repository.dart';

class VolunteersRepositoryImpl implements VolunteersRepository {
  const VolunteersRepositoryImpl(this._api);

  static const _board = '/api/v1/community/services';
  static const _desk = '/api/v1/admin/services';

  final ApiClient _api;

  @override
  Future<VolunteerBoard> board() async =>
      VolunteerBoard.fromJson(await _api.get<Map<String, dynamic>>(_board));

  @override
  Future<void> offer(String id, String message) =>
      _api.post<Object?>('$_board/$id/candidacy', {'message': message});

  @override
  Future<void> leave(String id) => _api.delete('$_board/$id/candidacy');

  @override
  Future<ServiceDesk> desk() async =>
      ServiceDesk.fromJson(await _api.get<Map<String, dynamic>>(_desk));

  @override
  Future<void> publish(Ministry ministry, Risk risk, ServiceDraft draft) =>
      _api.post<Object?>(_desk, {
        'ministryId': ministry.id,
        'risk': risk.code,
        ..._body(draft),
      });

  @override
  Future<void> edit(OrganizedService service, ServiceDraft draft) =>
      _api.put<Object?>('$_desk/${service.id}', {
        ..._body(draft),
        'version': service.version,
      });

  @override
  Future<void> close(OrganizedService service) => _api.post<Object?>(
    '$_desk/${service.id}/closure',
    {'version': service.version},
  );

  @override
  Future<void> cancel(OrganizedService service, String reason) =>
      _api.post<Object?>('$_desk/${service.id}/cancellation', {
        'reason': reason,
        'version': service.version,
      });

  @override
  Future<List<Volunteer>> people(String id) async => [
    for (final item in await _api.get<List<dynamic>>('$_desk/$id/people'))
      Volunteer.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> answer(String id, String accountId, {required bool accepted}) =>
      _api.post<Object?>('$_desk/$id/people/$accountId/answer', {
        'accepted': accepted,
      });

  @override
  Future<void> dismiss(String id, String accountId) =>
      _api.delete('$_desk/$id/people/$accountId');

  static Map<String, Object?> _body(ServiceDraft draft) => {
    'title': draft.title,
    'tasks': draft.tasks,
    'needs': draft.needs,
    'schedule': draft.schedule,
    'place': draft.place,
    'capacity': draft.capacity,
    'until': toIsoDay(draft.until),
    'chat': draft.chat,
  };
}
