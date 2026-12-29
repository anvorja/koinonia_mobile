import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/domain/entities/church_role.dart';
import '../../domain/entities/office_person.dart';
import '../providers/office_providers.dart';

/// What someone does now in the church, and how to take it away.
class HeldRoleRow extends StatelessWidget {
  const HeldRoleRow({
    super.key,
    required this.person,
    required this.held,
    required this.removable,
  });

  final OfficePerson person;
  final HeldRole held;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final until = switch (held.lastDay) {
      null => '',
      final day => ', hasta el ${formatDate(day)}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text('${held.label}$until'),
        if (removable)
          ConfirmButton(
            key: ValueKey('take-${held.id}'),
            removes: true,
            label: 'Quitar ${held.label}',
            message: '${person.name} perderá estos permisos de inmediato.',
            confirmLabel: 'Quitar rol',
            onConfirm: () => changeOffice(
              context,
              (office) => office.takeRole(person, held),
            ),
          ),
      ],
    );
  }
}

class GiveRole extends ConsumerStatefulWidget {
  const GiveRole({super.key, required this.person, required this.options});

  final OfficePerson person;
  final List<ChurchRole> options;

  @override
  ConsumerState<GiveRole> createState() => _GiveRoleState();
}

class _GiveRoleState extends ConsumerState<GiveRole> with Attempt {
  bool _open = false;
  ChurchRole? _role;
  ChurchScope? _scope;
  DateTime? _lastDay;

  void _show(bool open) => setState(() {
    _open = open;
    _role = null;
    _scope = null;
    _lastDay = null;
    error = null;
  });

  Future<void> _give() async {
    final role = _role;
    if (role == null) return setState(() => error = 'Elige un rol.');
    if (role.leads != null && _scope == null) {
      return setState(() => error = 'Elige qué va a liderar.');
    }
    final done = await attempt(
      () => changeOffice(
        context,
        (office) => office.giveRole(
          widget.person,
          role,
          scope: _scope,
          lastDay: _lastDay,
        ),
      ),
    );
    if (done && mounted) _show(false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return OutlinedButton(
        onPressed: () => _show(true),
        child: const Text('Dar un rol'),
      );
    }
    final person = widget.person;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${person.name}, código ${person.code}, tendrá los permisos de este '
          'rol de inmediato.',
        ),
        const SizedBox(height: 16),
        ChoiceField<ChurchRole>(
          label: 'Rol',
          options: {for (final role in widget.options) role: role.label},
          value: _role,
          onChanged: (role) => setState(() {
            _role = role;
            _scope = null;
            error = null;
          }),
        ),
        if (_role?.leads case final kind?) _scopeField(kind),
        DateField(
          label: 'Último día (opcional)',
          value: _lastDay,
          optional: true,
          daysAhead: 3650,
          help: 'Déjalo vacío si no tiene fecha de cierre.',
          onChanged: (day) => setState(() => _lastDay = day),
        ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed: busy ? null : _give,
              child: Text(busy ? 'Guardando…' : 'Dar este rol'),
            ),
            OutlinedButton(
              onPressed: busy ? null : () => _show(false),
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _scopeField(ScopeKind kind) => AsyncSection<ChurchScope>(
    value: ref.watch(scopesProvider),
    only: (scope) =>
        scope.kind == kind &&
        !widget.person.roles.any((held) => held.scopeId == scope.id),
    empty: 'No hay ${kind.many} para darle. Se crean en la web.',
    onRetry: () => ref.invalidate(scopesProvider),
    builder: (scopes) => ChoiceField<ChurchScope>(
      key: ValueKey(kind),
      label: kind.label,
      options: {for (final scope in scopes) scope: scope.name},
      value: _scope,
      onChanged: (scope) => setState(() {
        _scope = scope;
        error = null;
      }),
    ),
  );
}
