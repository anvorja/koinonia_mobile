import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/meeting.dart';
import '../../domain/repositories/groups_repository.dart';

class GroupsRepositoryImpl implements GroupsRepository {
  const GroupsRepositoryImpl(this._api);

  static const _board = '/api/v1/community/groups';
  static const _groups = '/api/v1/groups';

  final ApiClient _api;

  @override
  Future<GroupBoard> board() async =>
      GroupBoard.fromJson(await _api.get<Map<String, dynamic>>(_board));

  @override
  Future<void> ask(String id, String message) =>
      _api.post<Object?>('$_board/$id/membership', {'message': message});

  @override
  Future<void> leave(String id) => _api.delete('$_board/$id/membership');

  @override
  Future<List<OwnGroup>> own() async => [
    for (final item in await _api.get<List<dynamic>>('/api/v1/me/groups'))
      OwnGroup.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> propose(GroupDraft draft, GroupHome home) => _api.post<Object?>(
    '$_groups/proposals',
    {...draft.toJson(), ...home.toJson()},
  );

  @override
  Future<void> edit(OwnGroup group, GroupDraft draft) => _api.put<Object?>(
    '$_groups/${group.id}',
    {...draft.toJson(), 'version': group.version},
  );

  @override
  Future<void> move(OwnGroup group, GroupHome home) => _api.put<Object?>(
    '$_groups/${group.id}/home',
    {...home.toJson(), 'version': group.version},
  );

  @override
  Future<void> withdraw(String id) => _api.delete('$_groups/$id');

  @override
  Future<void> host(String id, String place) =>
      _api.put<Object?>('$_groups/$id/hosting', {'place': place});

  @override
  Future<void> stopHosting(String id) => _api.delete('$_groups/$id/hosting');

  @override
  Future<void> linkChat(String id, String link) =>
      _api.put<Object?>('$_groups/$id/chat', {'link': link});

  @override
  Future<List<GroupMember>> members(String id) async => [
    for (final item in await _api.get<List<dynamic>>('$_groups/$id/members'))
      GroupMember.fromJson(item as Map<String, dynamic>),
  ];

  @override
  Future<void> answer(String id, String accountId, {required bool accepted}) =>
      _api.post<Object?>('$_groups/$id/members/$accountId/answer', {
        'accepted': accepted,
      });

  @override
  Future<void> remove(String id, String accountId) =>
      _api.delete('$_groups/$id/members/$accountId');

  @override
  Future<MeetingAgenda> meetings(String id) async => MeetingAgenda.fromJson(
    await _api.get<Map<String, dynamic>>('$_groups/$id/meetings'),
  );

  @override
  Future<void> plan(String id, MeetingPlan plan) => _api.put<Object?>(
    '$_groups/$id/meetings/${toIsoDay(plan.day)}',
    plan.toJson(),
  );

  @override
  Future<void> attend(String id, DateTime day, {required bool? going}) {
    final path = '$_groups/$id/meetings/${toIsoDay(day)}/attendance';
    return going == null
        ? _api.delete(path)
        : _api.put<Object?>(path, {'going': going});
  }
}
