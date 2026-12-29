import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';
import 'form_buttons.dart';

class OwnOfferBlock extends StatefulWidget {
  const OwnOfferBlock({super.key, required this.emergency});

  final OpenEmergency emergency;

  @override
  State<OwnOfferBlock> createState() => _OwnOfferBlockState();
}

class _OwnOfferBlockState extends State<OwnOfferBlock> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final OpenEmergency(:id, :offer) = widget.emergency;
    if (_writing) {
      return _OfferForm(
        id: id,
        offer: offer,
        onClose: () => setState(() => _writing = false),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('Ayudar a otros', style: Theme.of(context).textTheme.titleMedium),
        if (offer != null) ...[
          Text('Ofreciste: ${Aid.describe(offer.aids)}'),
          if (offer.details case final details?) Text(details),
          const Text('No salgas hasta que te lo pidan.'),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _writing = true),
              child: Text(
                offer == null ? 'Puedo ayudar' : 'Cambiar lo que ofrezco',
              ),
            ),
            OutlinedButton(
              onPressed: () => context.go('/inicio/donaciones'),
              child: const Text('Llevar cosas'),
            ),
          ],
        ),
        if (offer != null)
          ConfirmButton(
            removes: true,
            label: 'Ya no puedo ayudar',
            message: 'Borramos lo que ofreciste. Puedes volver a ofrecerlo.',
            confirmLabel: 'Sí, borrarlo',
            onConfirm: () => changeEmergency(
              context,
              (repository) => repository.withdrawOffer(id),
            ),
          ),
      ],
    );
  }
}

class _OfferForm extends StatefulWidget {
  const _OfferForm({
    required this.id,
    required this.offer,
    required this.onClose,
  });

  final String id;
  final OwnOffer? offer;
  final VoidCallback onClose;

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> with Attempt {
  late Set<Aid> _aids = widget.offer?.aids ?? const {};
  late final _details = TextEditingController(text: widget.offer?.details);

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.offer(widget.id, _aids, _details.text),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const FieldLabel('¿En qué puedes ayudar?'),
      for (final each in Aid.values)
        CheckField(
          label: each.label,
          value: _aids.contains(each),
          onChanged: (checked) => setState(() {
            _aids = checked ? {..._aids, each} : _aids.difference({each});
            error = null;
          }),
        ),
      const SizedBox(height: 16),
      LabeledField(
        label: 'Detalles (opcional)',
        help: 'Por ejemplo: cuántas personas caben.',
        controller: _details,
        maxLength: 300,
        maxLines: 4,
      ),
      FormButtons(
        label: 'Ofrecer mi ayuda',
        busy: busy,
        error: error,
        onSend: _aids.isEmpty ? null : _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
