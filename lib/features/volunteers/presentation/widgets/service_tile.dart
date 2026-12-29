import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../../groups/presentation/group_labels.dart';
import '../../../groups/presentation/widgets/form_buttons.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';
import '../volunteer_labels.dart';
import 'service_facts.dart';

class ServiceTile extends StatefulWidget {
  const ServiceTile({super.key, required this.service, required this.ready});

  final Service service;

  /// Nothing is missing to offer oneself.
  final bool ready;

  @override
  State<ServiceTile> createState() => _ServiceTileState();
}

class _ServiceTileState extends State<ServiceTile> with Attempt {
  final _message = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _offer() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeVolunteers(
        context,
        (volunteers) => volunteers.offer(widget.service.id, _message.text),
      ),
    );
    if (done && mounted) setState(() => _writing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = widget.service;
    final about = service.about;
    final standing = describeStanding(service);
    final open = service.ended == null;
    final serving = service.serving;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(about.title, style: theme.textTheme.titleMedium),
          Text(standing ?? service.ministry, style: theme.textTheme.labelLarge),
          if (standing != null) Text(service.ministry),
          ServiceFacts(about: about, risk: service.risk),
          Text(
            open && !serving
                ? '${describeLeaders(service.leaders)}. '
                      '${describeSpots(service.spots)}. Puedes ofrecerte hasta '
                      'el ${formatDate(about.until)}'
                : describeLeaders(service.leaders),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (about.chat case final chat?) WhatsAppGroup(chat),
          if (service.leading) const Text('Eres líder de este ministerio.'),
          if (open && (serving || service.status == OfferStatus.asked))
            ConfirmButton(
              removes: true,
              label: serving
                  ? 'Dejar de servir aquí'
                  : 'Retirar mi ofrecimiento',
              message: serving
                  ? 'Le avisamos a quien lidera para que busque a otra persona. '
                        'Si estás en el grupo de WhatsApp, sal también de allí.'
                  : 'Quien lidera deja de verlo. Puedes volver a ofrecerte '
                        'cuando quieras.',
              confirmLabel: serving ? 'Sí, dejar de servir' : 'Sí, retirarlo',
              onConfirm: () => changeVolunteers(
                context,
                (volunteers) => volunteers.leave(service.id),
              ),
            ),
          if (service.status == null &&
              !service.leading &&
              widget.ready &&
              service.receives &&
              service.spots > 0)
            ..._ask(service),
        ],
      ),
    );
  }

  List<Widget> _ask(Service service) {
    if (!_writing) {
      return [
        Semantics(
          label: 'Ofrecerme para ${service.about.title}',
          button: true,
          excludeSemantics: true,
          onTap: () => setState(() => _writing = true),
          child: OutlinedButton(
            onPressed: () => setState(() => _writing = true),
            child: const Text('Ofrecerme'),
          ),
        ),
      ];
    }
    final waits = service.risk != Risk.none && !service.cleared;
    return [
      LabeledField(
        label: 'Mensaje para quien lidera (opcional)',
        controller: _message,
        maxLength: 300,
        maxLines: 5,
        help:
            'Verá tu nombre y este mensaje.'
            '${waits ? ' Como es una tarea delicada, un pastor hablará primero contigo.' : ''}',
      ),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Enviar',
        busy: busy,
        onSend: _offer,
        onBack: () => setState(() {
          _writing = false;
          error = null;
        }),
      ),
    ];
  }
}
