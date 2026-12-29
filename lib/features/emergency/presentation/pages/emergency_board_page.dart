import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';
import '../widgets/bulletins.dart';
import '../widgets/form_buttons.dart';
import '../widgets/publish_form.dart';
import '../widgets/request_tile.dart';
import '../widgets/team_block.dart';

/// Who asked for help and where they are, for who leads. The server decides.
class EmergencyBoardPage extends StatelessWidget {
  const EmergencyBoardPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Dirigir una emergencia',
    allowed: (account) => account.communityAccess,
    builder: (_) => _Board(id),
  );
}

class _Board extends ConsumerWidget {
  const _Board(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(emergencyBoardProvider(id));
    void again() => ref.invalidate(emergencyBoardProvider(id));
    final board = reading.value;
    if (board == null) {
      return SubPage(
        title: 'Dirigir una emergencia',
        children: [
          if (reading.hasError && !reading.isLoading)
            ErrorNotice(error: reading.error!, onRetry: again)
          else
            const LoadingNotice(),
        ],
      );
    }
    final EmergencyBoard(:emergency, :requests, :offers, :well) = board;
    final open = emergency.isOpen;
    final waiting = requests.where((each) => !each.helped);
    final theme = Theme.of(context);
    return SubPage(
      title: emergency.title,
      description: open
          ? 'No compartas quién pidió ayuda ni dónde está. En peligro, llama '
                'al 123.'
          : 'Esta emergencia ya está cerrada.',
      onRefresh: () async => again(),
      children: [
        Text(
          '${waiting.length == 1 ? '1 persona espera ayuda' : '${waiting.length} personas esperan ayuda'}, '
          '${well == 1 ? '1 dijo que está bien' : '$well dijeron que están bien'}. '
          'Entre todos son ${countPeople(board.people)}.',
        ),
        const SizedBox(height: 28),
        const SectionTitle('Necesitan ayuda'),
        if (requests.isEmpty)
          const Text('Nadie ha pedido ayuda.')
        else
          Panel(
            children: [
              for (final each in [
                ...waiting,
                ...requests.where((each) => each.helped),
              ])
                RequestTile(
                  key: ValueKey(each.accountId),
                  request: each,
                  board: board,
                ),
            ],
          ),
        const SizedBox(height: 28),
        if (offers.isNotEmpty) ...[
          const SectionTitle('Ofrecen ayuda'),
          Panel(
            children: [
              for (final (:id, :name, :aids, :details) in offers)
                Padding(
                  key: ValueKey(id),
                  padding: AppTheme.blockPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(name, style: theme.textTheme.titleMedium),
                      Text(Aid.describe(aids)),
                      if (details != null) Text('«$details»'),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        _Messages(board: board),
        const SizedBox(height: 28),
        _Zones(emergency: emergency),
        if (open && board.pastor) ...[
          const SizedBox(height: 28),
          TeamBlock(board: board),
        ],
        if (open) ...[
          const SizedBox(height: 28),
          ConfirmButton(
            removes: true,
            label: 'Cerrar la emergencia',
            message:
                'Se cancelan las salidas pendientes. Queda un resumen con '
                'cantidades y a los 30 días se borra lo que escribieron las '
                'personas. No se puede volver a abrir.',
            confirmLabel: 'Sí, cerrarla',
            onConfirm: () => changeEmergency(
              context,
              (repository) => repository.close(emergency),
            ),
          ),
        ],
      ],
    );
  }
}

class _Messages extends StatefulWidget {
  const _Messages({required this.board});

  final EmergencyBoard board;

  @override
  State<_Messages> createState() => _MessagesState();
}

class _MessagesState extends State<_Messages> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Mensajes para la comunidad'),
      if (_writing)
        PublishForm(
          id: widget.board.emergency.id,
          onClose: () => setState(() => _writing = false),
        )
      else if (widget.board.emergency.isOpen)
        OutlinedButton(
          onPressed: () => setState(() => _writing = true),
          child: const Text('Publicar un mensaje'),
        ),
      const SizedBox(height: 12),
      Bulletins(widget.board.bulletins),
    ],
  );
}

class _Zones extends StatefulWidget {
  const _Zones({required this.emergency});

  final LedEmergency emergency;

  @override
  State<_Zones> createState() => _ZonesState();
}

class _ZonesState extends State<_Zones> with Attempt {
  final _zones = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _zones.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.avoid(widget.emergency, _zones.text),
      ),
    );
    if (done && mounted) setState(() => _writing = false);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Zonas cerradas'),
      if (_writing) ...[
        LabeledField(
          label: 'Lugares a donde nadie debe entrar',
          help: 'Las ve toda la comunidad. Avisamos a quienes ya van.',
          controller: _zones,
          maxLength: 300,
          maxLines: 4,
        ),
        FormButtons(
          label: 'Guardar',
          busy: busy,
          error: error,
          onSend: _save,
          onClose: () => setState(() => _writing = false),
        ),
      ] else ...[
        Text(widget.emergency.closedZones ?? 'No hay ninguna.'),
        if (widget.emergency.isOpen) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => setState(() {
              _zones.text = widget.emergency.closedZones ?? '';
              _writing = true;
            }),
            child: const Text('Cambiar las zonas cerradas'),
          ),
        ],
      ],
    ],
  );
}
