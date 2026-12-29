import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';
import 'form_buttons.dart';

/// Someone who needs help, for who leads.
class RequestTile extends StatefulWidget {
  const RequestTile({super.key, required this.request, required this.board});

  final HelpRequest request;
  final EmergencyBoard board;

  @override
  State<RequestTile> createState() => _RequestTileState();
}

class _RequestTileState extends State<RequestTile> {
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final HelpRequest(:name, :sent, :at) = widget.request;
    final EmergencyBoard(:emergency) = widget.board;
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          Text(
            '${Need.describe(widget.request.needs)}, para '
            '${countPeople(widget.request.people)}',
          ),
          Text(widget.request.place ?? 'No escribió dónde está.'),
          if (widget.request.note case final note?) Text('«$note»'),
          Text(
            '${formatDay(at)}, ${formatTime(at)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (widget.request.helped) const Text('Ya recibió ayuda'),
          if (sent != null) ...[
            Text(
              sent.going
                  ? 'Van en camino: '
                        '${sent.helpers.map((each) => each.name).join(', ')}'
                  : 'Falta que acepten: '
                        '${sent.helpers.where((each) => !each.accepted).map((each) => each.name).join(', ')}',
            ),
            if (emergency.isOpen)
              ConfirmButton(
                removes: true,
                label: 'Cancelar la salida',
                message:
                    'Avisamos a quienes iban. Después puedes enviar a otras '
                    'personas.',
                confirmLabel: 'Sí, cancelarla',
                onConfirm: () => changeEmergency(
                  context,
                  (repository) => repository.callOff(emergency.id, sent.id),
                ),
              ),
          ] else if (emergency.isOpen && !widget.request.helped)
            if (_sending)
              _SendForm(
                request: widget.request,
                board: widget.board,
                onClose: () => setState(() => _sending = false),
              )
            else
              FilledButton(
                onPressed: () => setState(() => _sending = true),
                child: const Text('Enviar personas'),
              ),
        ],
      ),
    );
  }
}

class _SendForm extends StatefulWidget {
  const _SendForm({
    required this.request,
    required this.board,
    required this.onClose,
  });

  final HelpRequest request;
  final EmergencyBoard board;
  final VoidCallback onClose;

  @override
  State<_SendForm> createState() => _SendFormState();
}

class _SendFormState extends State<_SendForm> with Attempt {
  Set<String> _chosen = const {};
  bool _safe = false;

  Future<void> _send() async {
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.send(
          widget.board.emergency.id,
          widget.request.accountId,
          _chosen,
        ),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final helpers = widget.board.helpers.where(
      (each) => each.id != widget.request.accountId,
    );
    final zones = widget.board.emergency.closedZones;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Quiénes van'),
        const Text('Entre dos y seis personas. Nadie va solo.'),
        if (helpers.length < 2)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Faltan personas autorizadas. Un pastor las autoriza en «Tareas '
              'delicadas», con «Ir a ayudar en emergencias».',
            ),
          ),
        for (final each in helpers)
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
        const SizedBox(height: 8),
        CheckField(
          label: 'El lugar no está en una zona cerrada',
          help: zones == null
              ? 'Compruébalo antes de enviar a alguien.'
              : 'Zonas cerradas: $zones',
          value: _safe,
          onChanged: (checked) => setState(() => _safe = checked),
        ),
        FormButtons(
          label: 'Pedirles que vayan',
          busy: busy,
          error: error,
          onSend: _safe && _chosen.length >= 2 && _chosen.length <= 6
              ? _send
              : null,
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
