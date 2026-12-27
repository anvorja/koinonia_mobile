import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import '../widgets/member_tile.dart';

class GroupMembersPage extends ConsumerWidget {
  const GroupMembersPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = groupMembersProvider(id);
    return SubPage(
      title: 'Personas del grupo',
      description: 'Solo tú ves esta lista.',
      onRefresh: () async => ref.invalidate(provider),
      children: [
        AsyncSection<GroupMember>(
          value: ref.watch(provider),
          empty: 'Todavía nadie ha pedido ingreso.',
          onRetry: () => ref.invalidate(provider),
          // Whoever waits for an answer goes first.
          builder: (members) => Panel(
            children: [
              for (final status in MemberStatus.values)
                for (final member in members)
                  if (member.status == status)
                    MemberTile(
                      key: ValueKey(member.accountId),
                      groupId: id,
                      member: member,
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
