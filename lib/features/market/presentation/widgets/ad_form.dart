import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';

class AdForm extends StatefulWidget {
  const AdForm({super.key, this.ad, required this.onClose});

  /// To correct it.
  final OwnAd? ad;
  final VoidCallback onClose;

  @override
  State<AdForm> createState() => _AdFormState();
}

class _AdFormState extends State<AdForm> with Attempt {
  late final _known = widget.ad?.details;
  late final _title = TextEditingController(text: _known?.title);
  late final _about = TextEditingController(text: _known?.about);
  late final _neighborhood = TextEditingController(text: _known?.neighborhood);
  late final _contact = TextEditingController(text: _known?.contact);
  late final _employer = TextEditingController(text: _known?.employer);
  late final _schedule = TextEditingController(text: _known?.schedule);
  late final _pay = TextEditingController(text: _known?.pay);
  late AdKind _kind = _known?.kind ?? AdKind.business;
  late bool _paid = _known?.paid ?? true;
  late Contract? _contract = _known?.contract;

  @override
  void dispose() {
    for (final each in [
      _title,
      _about,
      _neighborhood,
      _contact,
      _employer,
      _schedule,
      _pay,
    ]) {
      each.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final job = _kind == AdKind.job;
    final contact = _contact.text.trim();
    // The server says what is missing.
    final details = AdDetails(
      kind: _kind,
      title: _title.text,
      about: _about.text,
      neighborhood: _neighborhood.text,
      paid: job ? null : _paid,
      contact: job || contact.isEmpty ? null : contact,
      employer: job ? _employer.text : null,
      schedule: job ? _schedule.text : null,
      contract: job ? _contract : null,
      pay: job ? _pay.text : null,
    );
    final done = await attempt(
      () => changeMarket(
        context,
        (market) => market.save(details, known: widget.ad),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final job = _kind == AdKind.job;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.ad == null)
          ChoiceField(
            label: 'Qué quieres publicar',
            options: const {
              AdKind.business: 'Un emprendimiento',
              AdKind.job: 'Un empleo',
            },
            value: _kind,
            onChanged: (kind) => setState(() => _kind = kind ?? _kind),
          ),
        if (widget.ad?.status == AdState.published)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'La oficina lo revisa otra vez. Mientras tanto no se muestra.',
            ),
          ),
        LabeledField(
          label: job ? 'Cargo' : 'Nombre del emprendimiento',
          controller: _title,
          maxLength: 100,
        ),
        LabeledField(
          label: job ? 'Qué trabajo es' : 'Qué ofreces',
          controller: _about,
          maxLength: 1000,
          maxLines: 6,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            job
                ? 'No pidas dinero, fotos ni datos de religión, embarazo o '
                      'salud.'
                : 'No se aceptan préstamos, inversiones, ventas en pirámide, '
                      'apuestas, alcohol, armas ni medicinas.',
          ),
        ),
        if (job)
          LabeledField(
            label: 'Quién contrata',
            controller: _employer,
            maxLength: 100,
          ),
        LabeledField(
          label: 'Barrio',
          help: 'No escribas la dirección de una casa.',
          controller: _neighborhood,
          maxLength: 100,
        ),
        if (job) ...[
          LabeledField(label: 'Horario', controller: _schedule, maxLength: 100),
          ChoiceField(
            label: 'Tipo de contrato',
            options: {for (final each in Contract.values) each: each.label},
            value: _contract,
            onChanged: (contract) => setState(() => _contract = contract),
          ),
          LabeledField(label: 'Pago', controller: _pay, maxLength: 100),
        ] else ...[
          ChoiceField(
            label: 'Modalidad',
            options: const {true: 'Pagado', false: 'Voluntario, sin cobro'},
            value: _paid,
            onChanged: (paid) => setState(() => _paid = paid ?? _paid),
          ),
          LabeledField(
            label: 'Cómo contactarte (opcional)',
            help: 'Lo ve toda la comunidad verificada.',
            controller: _contact,
            maxLength: 100,
          ),
        ],
        FormButtons(
          label: 'Enviar a la oficina',
          busy: busy,
          error: error,
          onSend: _send,
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
