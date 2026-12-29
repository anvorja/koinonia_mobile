import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/date_field.dart';
import '../providers/office_providers.dart';
import 'text_action.dart';

enum _Length {
  week('Una semana', 7),
  month('Un mes', 30),
  quarter('Tres meses', 90),
  date('Hasta una fecha', null),
  open('Hasta que la reactiven', null);

  const _Length(this.label, this.days);

  final String label;
  final int? days;
}

/// Takes the access away from an account, or gives it back.
class SuspensionAction extends StatefulWidget {
  const SuspensionAction({
    super.key,
    required this.personId,
    required this.name,
    required this.suspended,
  });

  final String personId;
  final String name;
  final bool suspended;

  @override
  State<SuspensionAction> createState() => _SuspensionActionState();
}

class _SuspensionActionState extends State<SuspensionAction> {
  _Length _length = _Length.open;
  DateTime? _day;

  DateTime? get _lastDay => switch (_length.days) {
    final days? => toChurchTime(DateTime.now()).add(Duration(days: days)),
    null => _length == _Length.date ? _day : null,
  };

  String get _end => switch (_lastDay) {
    final day? =>
      'Podrá ingresar de nuevo después del ${formatDate(day)}, sin que nadie '
          'haga nada. Al intentar ingresar, verá esa fecha.',
    null =>
      _length == _Length.date
          ? 'Elige el último día, máximo dentro de un año.'
          : 'Seguirá suspendida hasta que alguien la reactive.',
  };

  Future<void> _suspend(BuildContext context, String reason) async {
    if (_length == _Length.date && _day == null) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_END',
        message: 'Elige el último día de la suspensión.',
      );
    }
    try {
      await changeOffice(
        context,
        (office) => office.suspend(widget.personId, reason, lastDay: _lastDay),
      );
    } on AppFailure catch (failure) {
      // What is wrong with the reason says more than the general message.
      throw AppFailure(
        status: failure.status,
        code: failure.code,
        message: failure.details['reason'] ?? failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.suspended
      ? ConfirmButton(
          key: const ValueKey('reactivate'),
          label: 'Reactivar cuenta',
          message:
              '${widget.name} podrá ingresar de nuevo, con los roles que '
              'conserva.',
          confirmLabel: 'Sí, reactivar',
          onConfirm: () => changeOffice(
            context,
            (office) => office.reactivate(widget.personId),
          ),
        )
      : TextAction(
          key: const ValueKey('suspend'),
          removes: true,
          label: 'Suspender cuenta',
          message:
              '${widget.name} no podrá usar su cuenta ni sus roles durante '
              'ese tiempo. El cambio aplica de inmediato.',
          before: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChoiceField<_Length>(
                label: '¿Por cuánto tiempo?',
                options: {for (final each in _Length.values) each: each.label},
                value: _length,
                onChanged: (chosen) =>
                    setState(() => _length = chosen ?? _length),
              ),
              if (_length == _Length.date)
                DateField(
                  label: 'Último día de la suspensión',
                  value: _day,
                  daysAhead: 364,
                  onChanged: (day) => setState(() => _day = day),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(_end),
              ),
            ],
          ),
          field: 'Motivo',
          help:
              'Solo lo ven quienes pueden suspender cuentas. No escribas '
              'detalles íntimos.',
          maxLength: 300,
          send: 'Suspender',
          onSend: (reason) => _suspend(context, reason),
        );
}
