import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/office_report.dart';
import '../providers/office_providers.dart';
import 'suspension_action.dart';
import 'text_action.dart';

/// What the person who looks at a report can do with it now.
class AttendReport extends StatelessWidget {
  const AttendReport({super.key, required this.report});

  final OfficeReport report;

  @override
  Widget build(BuildContext context) {
    final id = report.listed.id;
    if (report.listed.isClosed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text('Respuesta que se envió: ${report.answer ?? ''}'),
          TextAction(
            label: 'Abrirla de nuevo',
            field: '¿Por qué se revisa otra vez?',
            help:
                'Queda a tu cargo y la persona verá que está en '
                'revisión.',
            send: 'Abrir de nuevo',
            onSend: (reason) => changeOffice(
              context,
              (office) => office.reopen(report, reason),
            ),
          ),
        ],
      );
    }
    if (!report.mine) return _Take(report: report);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Cuenta denunciada'),
        _Account(report: report),
        const SizedBox(height: 28),
        if (report.listed.account case final account?) ...[
          const SectionTitle('Medidas'),
          _Measures(report: report, account: account),
          const SizedBox(height: 28),
        ],
        const SectionTitle('Nota'),
        TextAction(
          label: 'Agregar una nota',
          field: 'Nota',
          help: 'Solo la lee el equipo. No se puede cambiar después.',
          send: 'Guardar',
          onSend: (text) =>
              changeOffice(context, (office) => office.addNote(id, text)),
        ),
        const SizedBox(height: 28),
        const SectionTitle('Terminar'),
        _Close(report: report),
      ],
    );
  }
}

class _Take extends StatefulWidget {
  const _Take({required this.report});

  final OfficeReport report;

  @override
  State<_Take> createState() => _TakeState();
}

class _TakeState extends State<_Take> with Attempt {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Text(switch (widget.report.listed.responsible) {
        final name? =>
          'La tiene a cargo $name. Si la tomas, quedará a tu nombre.',
        null => 'Para tomar medidas o responder, primero hazte cargo.',
      }),
      if (error case final error?) FormError(error),
      FilledButton(
        onPressed: busy
            ? null
            : () => attempt(
                () => changeOffice(
                  context,
                  (office) => office.take(widget.report),
                ),
              ),
        child: Text(busy ? 'Guardando…' : 'Hacerme cargo'),
      ),
    ],
  );
}

class _Account extends StatefulWidget {
  const _Account({required this.report});

  final OfficeReport report;

  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> with Attempt {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _link(String code) => changeOffice(
    context,
    (office) => office.linkAccount(widget.report, code),
  );

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    if (await attempt(() => _link(_code.text)) && mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.report.listed.account case final account?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text('${account.name}, código ${account.code}'),
          ConfirmButton(
            label: 'No es esta cuenta',
            message: 'La denuncia queda sin cuenta hasta que indiques otra.',
            confirmLabel: 'Sí, quitarla',
            onConfirm: () => _link(''),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Código de la cuenta',
          controller: _code,
          maxLength: 8,
          autocorrect: false,
          capitalization: TextCapitalization.characters,
          help:
              'Son 8 letras y números. La persona lo ve en su perfil, y la '
              'iglesia en «Personas y roles».',
        ),
        if (error case final error?) FormError(error),
        ValueListenableBuilder(
          valueListenable: _code,
          builder: (_, value, _) => OutlinedButton(
            onPressed: busy || value.text.trim().isEmpty ? null : _search,
            child: Text(busy ? 'Buscando…' : 'Indicar la cuenta'),
          ),
        ),
      ],
    );
  }
}

class _Measures extends ConsumerWidget {
  const _Measures({required this.report, required this.account});

  final OfficeReport report;
  final ReportPerson account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = report.listed.id;
    final suspends =
        ref.watch(authControllerProvider).value?.suspendsPeople == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (report.profileHidden) ...[
          const Text('Su perfil está oculto para la comunidad.'),
          ConfirmButton(
            label: 'Mostrarlo de nuevo',
            message: 'La comunidad volverá a ver su perfil.',
            confirmLabel: 'Sí, mostrarlo',
            onConfirm: () =>
                changeOffice(context, (office) => office.showProfile(id)),
          ),
        ] else
          TextAction(
            label: 'Ocultar su perfil',
            field: 'Motivo',
            help:
                'Solo lo lee el equipo. Podrá seguir usando su cuenta y verá '
                'que la iglesia ocultó su perfil.',
            send: 'Ocultar',
            onSend: (reason) => changeOffice(
              context,
              (office) => office.hideProfile(id, reason),
            ),
          ),
        if (report.suspended) const Text('Su cuenta está suspendida.'),
        if (suspends)
          SuspensionAction(
            personId: account.id,
            name: account.name,
            suspended: report.suspended,
          )
        else
          const Text(
            'Si hace falta suspender la cuenta, pídeselo a un pastor.',
          ),
      ],
    );
  }
}

class _Close extends StatefulWidget {
  const _Close({required this.report});

  final OfficeReport report;

  @override
  State<_Close> createState() => _CloseState();
}

class _CloseState extends State<_Close> {
  // Nothing chosen: the outcome stays written in the history.
  ReportOutcome? _outcome;

  @override
  Widget build(BuildContext context) => TextAction(
    label: 'Responder y terminar',
    before: ChoiceField(
      label: '¿Cómo termina? Solo lo ve el equipo',
      options: {for (final each in ReportOutcome.values) each: each.label},
      value: _outcome,
      onChanged: (outcome) => setState(() => _outcome = outcome),
    ),
    field: 'Respuesta para quien denunció',
    help:
        'La persona la leerá. No cuentes las medidas ni datos de otras '
        'personas.',
    send: 'Terminar',
    onSend: (answer) {
      final outcome = _outcome;
      if (outcome == null) {
        throw const AppFailure(
          status: 422,
          code: 'OUTCOME_NEEDED',
          message: 'Elige cómo termina.',
        );
      }
      return changeOffice(
        context,
        (office) => office.close(widget.report, outcome, answer),
      );
    },
  );
}
