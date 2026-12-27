import '../entities/group.dart';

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

  Future<List<GroupMember>> members(String id);

  Future<void> answer(String id, String accountId, {required bool accepted});

  Future<void> remove(String id, String accountId);
}
