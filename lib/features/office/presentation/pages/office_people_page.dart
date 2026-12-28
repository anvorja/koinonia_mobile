import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_person.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';
import '../widgets/suspension_action.dart';

class OfficePeoplePage extends StatelessWidget {
  const OfficePeoplePage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Suspender o reactivar',
    allowed: (account) => account.suspendsPeople,
    builder: (_) => const _People(),
  );
}

class _People extends ConsumerStatefulWidget {
  const _People();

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
    title: 'Suspender o reactivar',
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
              _Person(key: ValueKey(person.id), person: person),
          ],
        ),
      ),
    ],
  );
}

class _Person extends StatelessWidget {
  const _Person({super.key, required this.person});

  final OfficePerson person;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final roles = {for (final role in person.roles) role.label};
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
          Text(
            person.superAdmin
                ? 'Superadministrador'
                : roles.isEmpty
                ? 'Rol: ninguno'
                : roles.join(', '),
            style: quiet,
          ),
          if (person.suspended) ...[
            const StatusTag('Cuenta suspendida'),
            if (person.reason case final reason?) Text('Motivo: $reason'),
          ],
          if (person.canChange) ...[
            const SizedBox(height: 8),
            SuspensionAction(
              personId: person.id,
              name: person.name,
              suspended: person.suspended,
            ),
          ],
        ],
      ),
    );
  }
}
