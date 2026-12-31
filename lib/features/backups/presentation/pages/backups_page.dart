import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/backup_event.dart';
import '../providers/backups_providers.dart';

/// Who copied the data. The copy itself is only made on a computer: a phone is
/// lost more easily.
class BackupsPage extends StatelessWidget {
  const BackupsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Historial de respaldos',
    allowed: (account) => account.technical && !account.secondFactorNeeded,
    builder: (_) => const _Events(),
  );
}

class _Events extends ConsumerWidget {
  const _Events();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void again() => ref.invalidate(backupEventsProvider);
    return SubPage(
      title: 'Historial de respaldos',
      description:
          'Quién copió los datos, cuándo y desde dónde. Nadie puede cambiarlo '
          'ni borrarlo, tampoco tú. La copia se descarga en la web, desde un '
          'computador.',
      onRefresh: () async => again(),
      children: [
        AsyncSection<BackupEvent>(
          value: ref.watch(backupEventsProvider),
          empty: 'Todavía no hay movimientos.',
          onRetry: again,
          builder: (events) => Panel(
            children: [
              for (final each in events)
                SharingBlock(
                  key: ValueKey(each.id),
                  title: each.title,
                  standing:
                      '${formatDate(toChurchTime(each.at))}, ${formatTime(each.at)}',
                  facts: each.facts,
                  actions: const [],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
