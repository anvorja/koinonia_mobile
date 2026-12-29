import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_declaration.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

class OfficeDeclarationsPage extends StatelessWidget {
  const OfficeDeclarationsPage({super.key});

  static const path = '/perfil/administracion/verificaciones';

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.verifications.label,
    allowed: OfficeWork.verifications.isFor,
    builder: (_) => const _Waiting(),
  );
}

class _Waiting extends ConsumerWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: OfficeWork.verifications.label,
    description:
        'Personas que se registraron por su cuenta y esperan que la iglesia '
        'las confirme. Quien envió primero va primero.',
    onRefresh: () async => ref.invalidate(officeDeclarationsProvider),
    children: [
      AsyncSection<WaitingDeclaration>(
        value: ref.watch(officeDeclarationsProvider),
        empty: 'Nadie espera una verificación.',
        onRetry: () => ref.invalidate(officeDeclarationsProvider),
        builder: (waiting) => Panel(
          children: [
            for (final each in waiting)
              LinkRow(
                icon: Icons.how_to_reg_outlined,
                title: each.legalName,
                text:
                    'Código ${each.code}, desde el '
                    '${formatDate(toChurchTime(each.sentAt))}',
                onTap: () => context.go(
                  '${OfficeDeclarationsPage.path}/${each.accountId}',
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
