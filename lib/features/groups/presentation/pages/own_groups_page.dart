import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import '../widgets/group_form.dart';
import '../widgets/need_notice.dart';
import '../widgets/own_group_tile.dart';

class OwnGroupsPage extends ConsumerStatefulWidget {
  const OwnGroupsPage({super.key});

  @override
  ConsumerState<OwnGroupsPage> createState() => _OwnGroupsPageState();
}

class _OwnGroupsPageState extends ConsumerState<OwnGroupsPage> {
  bool _proposing = false;

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(groupBoardProvider).value;
    return SubPage(
      title: 'Tus grupos',
      description:
          'En los que estás, los que lideras, los que propusiste y los que '
          'recibes en tu casa.',
      onRefresh: () async => ref
        ..invalidate(groupBoardProvider)
        ..invalidate(ownGroupsProvider),
      children: [
        if (board?.need case final need?)
          NeedNotice(need)
        else if (_proposing)
          GroupForm(onClose: () => setState(() => _proposing = false))
        else if (board != null)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => setState(() => _proposing = true),
              child: const Text('Proponer un grupo'),
            ),
          ),
        const SizedBox(height: 24),
        AsyncSection<OwnGroup>(
          value: ref.watch(ownGroupsProvider),
          empty: 'Todavía no estás en ningún grupo.',
          onRetry: () => ref.invalidate(ownGroupsProvider),
          builder: (groups) => Panel(
            children: [
              for (final group in groups)
                OwnGroupTile(key: ValueKey(group.id), group: group),
            ],
          ),
        ),
      ],
    );
  }
}
