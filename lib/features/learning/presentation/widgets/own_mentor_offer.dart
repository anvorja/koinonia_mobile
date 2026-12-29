import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';

class OwnMentorOffer extends StatefulWidget {
  const OwnMentorOffer({
    super.key,
    required this.offer,
    required this.mayTeachMinors,
  });

  final MentorOffer? offer;
  final bool mayTeachMinors;

  @override
  State<OwnMentorOffer> createState() => _OwnMentorOfferState();
}

class _OwnMentorOfferState extends State<OwnMentorOffer> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    void write() => setState(() => _writing = true);
    if (_writing) {
      return _OfferForm(
        offer: offer,
        mayTeachMinors: widget.mayTeachMinors,
        onClose: () {
          if (mounted) setState(() => _writing = false);
        },
      );
    }
    if (offer == null) {
      return OutlinedButton(
        onPressed: write,
        child: const Text('Ofrecerme como mentor'),
      );
    }
    return Panel(
      children: [
        SharingBlock(
          title: 'Te ofreciste como mentor',
          standing: switch (offer.status) {
            Review.waiting => 'La oficina lo está revisando.',
            Review.published => 'La comunidad ya puede verte.',
            _ => 'No está publicado. Motivo: ${offer.answer}',
          },
          facts: [Area.describe(offer.draft.areas), offer.draft.about],
          actions: [
            OutlinedButton(
              onPressed: write,
              child: const Text('Cambiar lo que ofrezco'),
            ),
            ConfirmButton(
              removes: true,
              label: 'Ya no quiero ser mentor',
              message:
                  'Dejas de aparecer y se retiran las solicitudes sin '
                  'responder. Las mentorías que ya empezaron siguen.',
              confirmLabel: 'Sí, dejar de aparecer',
              onConfirm: () => changeLearning(
                context,
                (learning) => learning.withdrawMentor(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OfferForm extends StatefulWidget {
  const _OfferForm({
    required this.offer,
    required this.mayTeachMinors,
    required this.onClose,
  });

  final MentorOffer? offer;
  final bool mayTeachMinors;
  final VoidCallback onClose;

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> with Attempt {
  late final _known = widget.offer?.draft;
  late Set<Area> _areas = _known?.areas ?? const {};
  late final _about = TextEditingController(text: _known?.about);
  late final _places = TextEditingController(text: '${_known?.places ?? 1}');
  late bool _minors = _known?.minors ?? false;

  @override
  void dispose() {
    _about.dispose();
    _places.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final done = await attempt(
      () => changeLearning(
        context,
        (learning) => learning.offerMentor((
          areas: _areas,
          about: _about.text,
          places: int.tryParse(_places.text) ?? 0,
          minors: _minors,
        )),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const FieldLabel('¿En qué puedes ayudar?'),
      for (final each in Area.values)
        CheckField(
          label: each.label,
          value: _areas.contains(each),
          onChanged: (checked) => setState(
            () => _areas = checked
                ? {..._areas, each}
                : _areas.difference({each}),
          ),
        ),
      const SizedBox(height: 16),
      LabeledField(
        label: 'Cuenta qué sabes y cómo puedes ayudar',
        help:
            'Es gratis. No reemplaza la consejería de un pastor ni a un '
            'profesional de la salud.',
        controller: _about,
        maxLength: 600,
        maxLines: 6,
      ),
      LabeledField(
        label: 'A cuántas personas a la vez',
        help: 'Entre 1 y 5.',
        controller: _places,
        maxLength: 1,
        keyboardType: TextInputType.number,
      ),
      if (widget.mayTeachMinors || _minors)
        CheckField(
          label: 'También acompaño a menores de edad',
          help: 'Hablas solo con el adulto que los representa.',
          value: _minors,
          onChanged: (checked) => setState(() => _minors = checked),
        ),
      if (widget.offer?.status == Review.published)
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Al enviarlo, la oficina lo revisa de nuevo y mientras tanto no '
            'apareces.',
          ),
        ),
      FormButtons(
        label: 'Enviar a la oficina',
        busy: busy,
        error: error,
        onSend: _areas.isEmpty ? null : _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
