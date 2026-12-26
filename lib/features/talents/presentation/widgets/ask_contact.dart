import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/talent.dart';
import '../providers/talents_providers.dart';

class AskContact extends ConsumerStatefulWidget {
  const AskContact({super.key, required this.talent, required this.name});

  final Talent talent;
  final String name;

  @override
  ConsumerState<AskContact> createState() => _AskContactState();
}

class _AskContactState extends ConsumerState<AskContact>
    with AutomaticKeepAliveClientMixin, Attempt {
  final _message = TextEditingController();
  bool _open = false;
  bool _sent = false;
  bool _sharePhone = false;

  @override
  bool get wantKeepAlive => _open;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _show(bool open) {
    setState(() {
      _open = open;
      error = null;
    });
    updateKeepAlive();
  }

  Future<void> _send() async {
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => ref
          .read(talentsRepositoryProvider)
          .ask(
            talentId: widget.talent.id,
            message: _message.text,
            sharePhone: _sharePhone,
          ),
    );
    if (!done) return;
    container.invalidate(contactsProvider);
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_sent) {
      return Semantics(
        liveRegion: true,
        child: Text(
          'Enviamos tu solicitud. La respuesta llegará a «Contactos».',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      );
    }
    if (!_open) {
      return FilledButton(
        onPressed: () => _show(true),
        child: Text(
          'Pedir contacto',
          semanticsLabel: 'Pedir contacto por ${widget.talent.about.title}',
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Mensaje para ${widget.name}',
          controller: _message,
          maxLength: 500,
          maxLines: 6,
          help: 'Cuéntale qué necesitas. Verá tu nombre y decidirá si acepta.',
        ),
        CheckField(
          label: 'Compartir mi teléfono si acepta',
          help:
              'Es el que escribiste en «Tus datos». Puedes retirarlo después.',
          value: _sharePhone,
          onChanged: (checked) => setState(() => _sharePhone = checked),
        ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: busy ? null : _send,
              child: Text(busy ? 'Enviando…' : 'Enviar solicitud'),
            ),
            OutlinedButton(
              onPressed: () => _show(false),
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
