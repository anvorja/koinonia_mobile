import '../entities/group.dart';
import '../entities/meeting.dart';

abstract interface class GroupsRepository {
  Future<GroupBoard> board();

  Future<void> ask(String id, String message);

  /// Leaves the group, or takes back what was asked.
  Future<void> leave(String id);

  Future<List<OwnGroup>> own();

  Future<void> propose(GroupDraft draft, GroupHome home);

  Future<void> edit(OwnGroup group, GroupDraft draft);

  Future<void> move(OwnGroup group, GroupHome home);

  /// Deletes what was proposed.
  Future<void> withdraw(String id);

  Future<void> host(String id, String place);

  Future<void> stopHosting(String id);

  /// The WhatsApp group of the leader; an empty link takes it away.
  Future<void> linkChat(String id, String link);

  Future<List<GroupMember>> members(String id);

  Future<void> answer(String id, String accountId, {required bool accepted});

  Future<void> remove(String id, String accountId);

  Future<MeetingAgenda> meetings(String id);

  /// Changes, cancels or adds the meeting of one day.
  Future<void> plan(String id, MeetingPlan plan);

  /// Without [going], it takes back the answer.
  Future<void> attend(String id, DateTime day, {required bool? going});
}
