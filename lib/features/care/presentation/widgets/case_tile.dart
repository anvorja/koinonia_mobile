import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../domain/entities/care.dart';
import '../providers/care_providers.dart';
import 'visit_facts.dart';

class CaseTile extends StatefulWidget {
  const CaseTile({super.key, required this.care, required this.desk});

  final CareCase care;
  final CareDesk desk;

  @override
  State<CaseTile> createState() => _CaseTileState();
}

enum _Form { visit, responsible }

class _CaseTileState extends State<CaseTile> {
  _Form? _open;

  void _close() {
    if (mounted) setState(() => _open = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final care = widget.care;
    final CareCase(:name, :mine, :waiting, :visit, :visitsDone) = care;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          if (!waiting && !mine)
            Text(
              'Responsable: ${care.responsible ?? 'Sin nombre'}',
              style: theme.textTheme.labelLarge,
            ),
          Text('Ayuda: ${Help.describe(care.help)}'),
          if (visit != null) VisitFacts(visit: visit, title: visit.state.label),
          Text(
            'Desde el ${formatDate(toChurchTime(care.createdAt))}. '
            '${switch (visitsDone) {
              0 => 'Todavía sin visitas.',
              1 => 'Una visita hecha.',
              _ => '$visitsDone visitas hechas.',
            }}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (mine && care.talkPending)
            Text(
              'Ya hubo una visita. Pregúntale cómo le fue antes de proponer '
              'otra.',
              style: theme.textTheme.labelLarge,
            ),
          ...switch (_open) {
            _Form.visit => [
              _VisitForm(
                care: care,
                companions: widget.desk.companions,
                onClose: _close,
              ),
            ],
            _Form.responsible => [
              _ResponsibleForm(
                care: care,
                team: widget.desk.team,
                onClose: _close,
              ),
            ],
            null => _actions(context),
          },
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final care = widget.care;
    final CareCase(:name, :mine, :visit) = care;
    final going = visit != null && visit.state.isOpen;
    return [
      if (mine) _PhoneReader(care: care),
      if (care.waiting)
        ActionButton(
          label: 'Yo me encargo',
          onPressed: () => changeCare(context, (cases) => cases.give(care)),
        ),
      if (mine && care.talkPending)
        ActionButton(
          label: 'Ya hablé con la persona',
          onPressed: () => changeCare(context, (cases) => cases.talked(care)),
        ),
      if (mine && !care.talkPending && !going)
        FilledButton(
          onPressed: () => setState(() => _open = _Form.visit),
          child: const Text('Proponer una visita'),
        ),
      if (mine &&
          visit != null &&
          visit.state == CareVisitState.proposed &&
          !care.usesApp)
        ConfirmButton(
          label: 'La persona aceptó',
          message:
              'Confirma que $name sabe el día, la hora y quiénes van, y dijo '
              'que sí. Quienes van verán su dirección.',
          confirmLabel: 'Sí, aceptó',
          onConfirm: () =>
              changeCare(context, (cases) => cases.acceptFor(care, visit)),
        ),
      if (mine && going)
        ConfirmButton(
          removes: true,
          label: 'Cancelar la visita',
          message:
              'Avisamos a quienes iban y a la persona. Después puedes proponer '
              'otra.',
          confirmLabel: 'Sí, cancelarla',
          onConfirm: () =>
              changeCare(context, (cases) => cases.cancel(care, visit)),
        ),
      OutlinedButton(
        onPressed: () => setState(() => _open = _Form.responsible),
        child: const Text('Elegir quién se encarga'),
      ),
      ConfirmButton(
        removes: true,
        label: 'Cerrar el caso',
        message:
            '$name ya no necesita acompañamiento. Si hay una visita '
            'pendiente, se cancela. El caso se borra a los 90 días.',
        confirmLabel: 'Sí, cerrarlo',
        onConfirm: () => changeCare(context, (cases) => cases.close(care)),
      ),
    ];
  }
}

/// Each reading is recorded, so it happens only when asked for.
class _PhoneReader extends StatefulWidget {
  const _PhoneReader({required this.care});

  final CareCase care;

  @override
  State<_PhoneReader> createState() => _PhoneReaderState();
}

class _PhoneReaderState extends State<_PhoneReader> with Attempt {
  bool _asked = false;
  String? _phone;

  Future<void> _read() => attempt(
    () => changeCare(context, (cases) async {
      _phone = await cases.phone(widget.care);
      _asked = true;
    }),
  );

  @override
  Widget build(BuildContext context) {
    if (!_asked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: busy ? null : _read,
            child: Text(busy ? 'Abriendo…' : 'Ver el teléfono'),
          ),
          if (error case final error?) FormError(error),
        ],
      );
    }
    return switch (_phone) {
      final phone? => OutsideButton(
        label: 'Llamar al $phone',
        link: 'tel:$phone',
        failure: 'No pudimos abrir el teléfono.',
      ),
      null => const Text(
        'No tenemos un teléfono al que haya permitido que le llamemos.',
      ),
    };
  }
}

class _VisitForm extends StatefulWidget {
  const _VisitForm({
    required this.care,
    required this.companions,
    required this.onClose,
  });

  final CareCase care;
  final List<CarePerson> companions;
  final VoidCallback onClose;

  @override
  State<_VisitForm> createState() => _VisitFormState();
}

class _VisitFormState extends State<_VisitForm> with Attempt {
  DateTime? _day;
  String? _at;
  Set<String> _chosen = const {};

  Future<void> _send(DateTime day, String at) async {
    final done = await attempt(
      () => changeCare(
        context,
        (cases) => cases.propose(widget.care, day, at, _chosen),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final (day, at) = (_day, _at);
    final needed = widget.care.needed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateField(
          label: 'Día',
          value: day,
          daysAhead: 60,
          onChanged: (day) => setState(() {
            _day = day;
            error = null;
          }),
        ),
        HourField(
          question: 'Hora de la visita',
          value: at,
          onChanged: (at) => setState(() {
            _at = at;
            error = null;
          }),
        ),
        const FieldLabel('Quiénes van'),
        Text(
          needed == 2
              ? 'La primera visita la hacen dos personas o más, máximo cuatro.'
              : 'Máximo cuatro personas.',
        ),
        if (widget.companions.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Todavía nadie tiene autorización para estar con personas '
              'vulnerables. Un pastor la da en «Tareas delicadas».',
            ),
          ),
        for (final each in widget.companions)
          CheckField(
            label: each.name,
            value: _chosen.contains(each.id),
            onChanged: (checked) => setState(() {
              _chosen = checked
                  ? {..._chosen, each.id}
                  : _chosen.difference({each.id});
              error = null;
            }),
          ),
        const SizedBox(height: 16),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed:
                  busy || day == null || at == null || _chosen.length < needed
                  ? null
                  : () => _send(day, at),
              child: Text(busy ? 'Enviando…' : 'Proponer la visita'),
            ),
            OutlinedButton(
              onPressed: busy ? null : widget.onClose,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResponsibleForm extends StatefulWidget {
  const _ResponsibleForm({
    required this.care,
    required this.team,
    required this.onClose,
  });

  final CareCase care;
  final List<CarePerson> team;
  final VoidCallback onClose;

  @override
  State<_ResponsibleForm> createState() => _ResponsibleFormState();
}

class _ResponsibleFormState extends State<_ResponsibleForm> with Attempt {
  String? _chosen;

  Future<void> _send() async {
    final done = await attempt(
      () => changeCare(
        context,
        (cases) => cases.give(widget.care, accountId: _chosen),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ChoiceField<String>(
        label: 'Quién se encarga',
        hint: 'Elige a una persona',
        value: _chosen,
        options: {for (final each in widget.team) each.id: each.name},
        onChanged: (chosen) => setState(() {
          _chosen = chosen;
          error = null;
        }),
      ),
      if (error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            onPressed: busy || _chosen == null ? null : _send,
            child: Text(busy ? 'Guardando…' : 'Guardar'),
          ),
          OutlinedButton(
            onPressed: busy ? null : widget.onClose,
            child: const Text('Volver'),
          ),
        ],
      ),
    ],
  );
}
