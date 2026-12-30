import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/newcomer.dart';
import '../providers/newcomers_providers.dart';
import '../widgets/newcomer_tile.dart';
import '../widgets/register_visitor.dart';

class NewcomersPage extends StatelessWidget {
  const NewcomersPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.newcomers.label,
    allowed: OfficeWork.newcomers.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desk = ref.watch(newcomerDeskProvider);
    // Who runs the platform chooses who accompanies, and is not one of them.
    final technical =
        ref.watch(authControllerProvider).value?.technical ?? false;
    final people = desk.value?.people ?? const [];
    void again() => ref.invalidate(newcomerDeskProvider);
    Widget panel(Iterable<Newcomer> some) => Panel(
      children: [
        for (final each in some)
          NewcomerTile(
            key: ValueKey((each.id, each.version)),
            person: each,
            team: desk.value?.team ?? const [],
            accompanies: !technical,
          ),
      ],
    );
    final mine = people.where((each) => each.mine);
    final others = people.where((each) => !each.mine && !each.waiting);
    return SubPage(
      title: OfficeWork.newcomers.label,
      description:
          'Quienes nos visitan por primera vez o son nuevas en la '
          'congregación. Acompáñalas sin presionar: ellas eligen hasta dónde.',
      onRefresh: () async => again(),
      children: [
        const RegisterVisitor(),
        const SizedBox(height: 28),
        if (mine.isNotEmpty) ...[
          const SectionTitle('Las acompañas tú'),
          panel(mine),
          const SizedBox(height: 28),
        ],
        const SectionTitle('Esperan a alguien'),
        AsyncSection<Newcomer>(
          value: desk.whenData((desk) => desk.people),
          only: (each) => each.waiting,
          empty: 'Nadie está esperando.',
          onRetry: again,
          builder: panel,
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Las acompaña alguien más'),
          panel(others),
        ],
      ],
    );
  }
}
