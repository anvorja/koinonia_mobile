import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../planner/presentation/widgets/open_call_card.dart';
import '../../../territory/presentation/providers/territory_providers.dart';
import '../../../territory/presentation/widgets/group_interest_card.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import '../widgets/community_group_tile.dart';
import '../widgets/need_notice.dart';

class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(groupBoardProvider);
    final need = value.value?.need;
    final watching = ref.watch(watchingProvider);
    return SubPage(
      title: 'Grupos en hogares',
      description:
          'Personas de la iglesia que se reúnen en una casa. La '
          'dirección la ven solo quienes entran.',
      onRefresh: () async {
        ref
          ..invalidate(groupBoardProvider)
          ..invalidate(groupInterestProvider);
      },
      children: [
        const WatchNotice(
          desk: (path: '/perfil/administracion', label: 'Abrir Administración'),
        ),
        if (!watching)
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                OutlinedButton(
                  onPressed: () => context.go('/inicio/grupos/mios'),
                  child: const Text('Tus grupos'),
                ),
                OutlinedButton(
                  onPressed: () => context.go('/inicio/grupos/mi-casa'),
                  child: const Text('Ofrecer mi casa'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        if (need != null && !watching) NeedNotice(need),
        AsyncSection<CommunityGroup>(
          value: value.whenData((board) => board.groups),
          empty:
              'Todavía no hay grupos aprobados. Puedes proponer uno en «Tus '
              'grupos».',
          onRetry: () => ref.invalidate(groupBoardProvider),
          builder: (groups) => Panel(
            children: [
              for (final group in groups)
                CommunityGroupTile(
                  key: ValueKey(group.id),
                  group: group,
                  ready: need == null && !watching,
                ),
            ],
          ),
        ),
        if (value.hasValue && need == null && !watching) ...const [
          GroupInterestCard(),
          OpenCallCard(),
        ],
      ],
    );
  }
}
