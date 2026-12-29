import '../../../../core/network/api_client.dart';
import '../../domain/entities/emergency.dart';
import '../../domain/repositories/emergency_repository.dart';

class EmergencyRepositoryImpl implements EmergencyRepository {
  const EmergencyRepositoryImpl(this._api);

  static const _own = '/api/v1/me/emergencies';
  static const _tasks = '/api/v1/me/emergency-tasks';
  static const _lead = '/api/v1/emergencies';

  final ApiClient _api;

  Future<void> _post(String path, [Map<String, Object?> body = const {}]) =>
      _api.post<Object?>(path, body);

  @override
  Future<CurrentEmergencies> current() async => CurrentEmergencies.fromJson(
    await _api.get('/api/v1/community/emergencies'),
  );

  @override
  Future<void> answer(String id, OwnAnswer answer) =>
      _api.put<Object?>('$_own/$id/answer', {
        'well': answer.well,
        'needs': [for (final each in answer.needs) each.code],
        'people': answer.people,
        'place': answer.place,
        'note': answer.note,
      });

  @override
  Future<void> forget(String id) => _api.delete('$_own/$id/answer');

  @override
  Future<void> offer(String id, Set<Aid> aids, String details) =>
      _api.put<Object?>('$_own/$id/offer', {
        'aids': [for (final each in aids) each.code],
        'details': details,
      });

  @override
  Future<void> withdrawOffer(String id) => _api.delete('$_own/$id/offer');

  @override
  Future<List<EmergencyTask>> tasks() async => [
    for (final each in await _api.get<List<dynamic>>(_tasks))
      EmergencyTask.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<void> answerTask(String taskId, {required bool going}) =>
      _post('$_tasks/$taskId/answer', {'going': going});

  @override
  Future<HelpPlace> place(String taskId) async {
    final json = await _api.get<Map<String, dynamic>>('$_tasks/$taskId/place');
    return (place: json['place'] as String?, note: json['note'] as String?);
  }

  @override
  Future<void> finish(String taskId) => _post('$_tasks/$taskId/end');

  @override
  Future<List<LedEmergency>> led() async => [
    for (final each in await _api.get<List<dynamic>>(_lead))
      LedEmergency.fromJson(each as Map<String, dynamic>),
  ];

  @override
  Future<void> open(EmergencyDraft draft) => _post(_lead, {
    'title': draft.title,
    'zone': draft.zone,
    'closedZones': draft.closedZones,
    'message': draft.message,
  });

  @override
  Future<EmergencyBoard> board(String id) async =>
      EmergencyBoard.fromJson(await _api.get('$_lead/$id'));

  @override
  Future<void> publish(String id, BulletinDraft draft) =>
      _post('$_lead/$id/bulletins', {
        'text': draft.text,
        'official': draft.official,
        'source': draft.source,
        'link': draft.link,
        'tellAll': draft.tellAll,
      });

  @override
  Future<void> avoid(LedEmergency emergency, String closedZones) =>
      _api.put<Object?>('$_lead/${emergency.id}/closed-zones', {
        'closedZones': closedZones,
        'version': emergency.version,
      });

  @override
  Future<void> close(LedEmergency emergency) =>
      _post('$_lead/${emergency.id}/close', {'version': emergency.version});

  @override
  Future<void> letIn(String id, String accountId) =>
      _api.put<Object?>('$_lead/$id/team/$accountId', const {});

  @override
  Future<void> takeOut(String id, String accountId) =>
      _api.delete('$_lead/$id/team/$accountId');

  @override
  Future<void> send(String id, String accountId, Set<String> helpers) =>
      _post('$_lead/$id/tasks', {
        'accountId': accountId,
        'helpers': [...helpers],
        'safe': true,
      });

  @override
  Future<void> callOff(String id, String taskId) =>
      _api.delete('$_lead/$id/tasks/$taskId');
}
