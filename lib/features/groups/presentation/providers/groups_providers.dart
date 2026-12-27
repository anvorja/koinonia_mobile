import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/groups_repository_impl.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/meeting.dart';
import '../../domain/repositories/groups_repository.dart';

final groupsRepositoryProvider = Provider<GroupsRepository>(
  (ref) => GroupsRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal, and with addresses: forgotten when nobody looks, so it never
// reaches the next person who signs in on this phone.
final groupBoardProvider = FutureProvider.autoDispose<GroupBoard>(
  (ref) => ref.watch(groupsRepositoryProvider).board(),
);

final ownGroupsProvider = FutureProvider.autoDispose<List<OwnGroup>>(
  (ref) => ref.watch(groupsRepositoryProvider).own(),
);

final groupMembersProvider = FutureProvider.autoDispose
    .family<List<GroupMember>, String>(
      (ref, id) => ref.watch(groupsRepositoryProvider).members(id),
    );

final groupMeetingsProvider = FutureProvider.autoDispose
    .family<MeetingAgenda, String>(
      (ref, id) => ref.watch(groupsRepositoryProvider).meetings(id),
    );

/// Runs [action] and reads everything again, also after a failure: what is on
/// the screen may be out of date.
Future<void> changeGroups(
  ProviderContainer container,
  Future<void> Function() action,
) async {
  try {
    await action();
  } finally {
    container
      ..invalidate(groupBoardProvider)
      ..invalidate(ownGroupsProvider)
      ..invalidate(groupMembersProvider)
      ..invalidate(groupMeetingsProvider);
  }
}
