import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/domain/entities/account.dart';
import '../../domain/entities/office_person.dart';
import '../providers/office_providers.dart';
import '../widgets/closure_action.dart';
import '../widgets/give_role.dart';
import '../widgets/office_gate.dart';
import '../widgets/suspension_action.dart';

class OfficePeoplePage extends StatelessWidget {
  const OfficePeoplePage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Personas y roles',
    allowed: (account) => account.managesPeople,
    builder: (account) => _People(account: account),
  );
}

class _People extends ConsumerStatefulWidget {
  const _People({required this.account});

  final Account account;

  @override
  ConsumerState<_People> createState() => _PeopleState();
}

class _PeopleState extends ConsumerState<_People> {
  final _text = TextEditingController();
  String _sought = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    setState(() => _sought = _text.text.trim());
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Personas y roles',
    description:
        'Dos personas pueden llamarse igual: confirma el código antes de '
        'hacer un cambio.',
    children: [
      LabeledField(
        label: 'Nombre o código',
        controller: _text,
        maxLength: 60,
        autocorrect: false,
        onSubmitted: (_) => _search(),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(onPressed: _search, child: const Text('Buscar')),
      ),
      const SizedBox(height: 28),
      SectionTitle(_sought.isEmpty ? 'Personas con roles' : 'Encontradas'),
      AsyncSection<OfficePerson>(
        value: ref.watch(officePeopleProvider(_sought)),
        empty: _sought.isEmpty
            ? 'Nadie tiene roles todavía.'
            : 'No encontramos a nadie con ese nombre o código.',
        onRetry: () => ref.invalidate(officePeopleProvider),
        builder: (people) => Panel(
          children: [
            for (final person in people)
              _Person(
                key: ValueKey(person.id),
                person: person,
                account: widget.account,
              ),
          ],
        ),
      ),
    ],
  );
}

class _Person extends StatelessWidget {
  const _Person({super.key, required this.person, required this.account});

  final OfficePerson person;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final offers = person.offers(account.grantableRoles);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            person.self ? '${person.name} (tú)' : person.name,
            style: theme.textTheme.titleMedium,
          ),
          Text('Código ${person.code}', style: quiet),
          if (account.verifiesPeople && !person.superAdmin)
            Text(person.relation ?? 'Relación por confirmar'),
          if (person.superAdmin)
            Text(
              'Superadministrador. Su acceso se define en el servidor.',
              style: quiet,
            )
          else if (person.roles.isEmpty)
            Text('Rol: ninguno', style: quiet),
          for (final held in person.roles)
            HeldRoleRow(
              key: ValueKey(held.id),
              person: person,
              held: held,
              removable:
                  person.canChange &&
                  account.grantableRoles.contains(held.role),
            ),
          if (!person.verified && person.canChange)
            Text(
              'Sin verificar. Para darle un rol de la iglesia, primero se '
              'verifica su cuenta.',
              style: quiet,
            ),
          if (person.suspended) ...[
            const StatusTag('Cuenta suspendida'),
            if (person.suspendedUntil case final day?)
              Text('Hasta el ${formatDate(day)}'),
            if (person.reason case final reason?) Text('Motivo: $reason'),
          ],
          if (person.closed) ...[
            const StatusTag('Cuenta borrada'),
            if (person.undoUntil case final day?)
              Text('Se puede deshacer hasta el ${formatDate(day)}.'),
            if (person.closedReason case final reason?) Text('Motivo: $reason'),
          ],
          if (offers.isNotEmpty) ...[
            const SizedBox(height: 8),
            GiveRole(person: person, options: offers),
          ],
          if (account.suspendsPeople &&
              !person.closed &&
              person.isBelow(account.grantableRoles)) ...[
            const SizedBox(height: 8),
            SuspensionAction(
              personId: person.id,
              name: person.name,
              suspended: person.suspended,
            ),
          ],
          if (account.closesAccounts &&
              person.isBelow(account.grantableRoles)) ...[
            const SizedBox(height: 8),
            ClosureAction(person: person),
          ],
        ],
      ),
    );
  }
}
