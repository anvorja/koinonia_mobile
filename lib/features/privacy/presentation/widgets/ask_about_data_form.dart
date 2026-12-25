import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/own_data.dart';
import '../providers/privacy_providers.dart';

class AskAboutDataForm extends ConsumerStatefulWidget {
  const AskAboutDataForm({super.key});

  @override
  ConsumerState<AskAboutDataForm> createState() => _AskAboutDataFormState();
}

class _AskAboutDataFormState extends ConsumerState<AskAboutDataForm> {
  final _message = TextEditingController();
  RequestKind _kind = RequestKind.correction;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(privacyRepositoryProvider).ask(_kind, _message.text);
      if (mounted) _message.clear();
      container.invalidate(ownDataProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Solicitud enviada')),
      );
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RadioGroup<RequestKind>(
        groupValue: _kind,
        onChanged: (kind) => setState(() => _kind = kind ?? _kind),
        child: Panel(
          children: [
            for (final kind in RequestKind.values)
              RadioListTile<RequestKind>(
                value: kind,
                title: Text(
                  kind.label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                controlAffinity: ListTileControlAffinity.trailing,
                contentPadding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
              ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      LabeledField(
        label: 'Cuéntanos',
        controller: _message,
        maxLength: 500,
        maxLines: 6,
        help:
            'Por ejemplo: «Me bauticé el 2 de diciembre, no el 25 de '
            'noviembre».',
      ),
      if (_error case final error?) FormError(error),
      OutlinedButton(
        onPressed: _busy ? null : _send,
        child: Text(_busy ? 'Enviando…' : 'Enviar solicitud'),
      ),
    ],
  );
}
