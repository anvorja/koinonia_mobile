import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

class ProfileNameForm extends ConsumerStatefulWidget {
  const ProfileNameForm({super.key, this.onSaved, this.onClose});

  final VoidCallback? onSaved;

  /// Leaves without saving. Null when there is no name to go back to.
  final VoidCallback? onClose;

  @override
  ConsumerState<ProfileNameForm> createState() => _ProfileNameFormState();
}

class _ProfileNameFormState extends ConsumerState<ProfileNameForm> {
  late final _name = TextEditingController(
    text: ref.read(authControllerProvider).value?.displayName,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await ref
          .read(profileRepositoryProvider)
          .rename(_name.text);
      auth.replace(account);
      if (mounted) widget.onSaved?.call();
      messenger.showSnackBar(const SnackBar(content: Text('Nombre guardado')));
    } on AppFailure catch (failure) {
      _error = failure.details['displayName'] ?? failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Nombre visible',
        controller: _name,
        maxLength: 60,
        capitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.nickname],
        onSubmitted: (_) => _save(),
        error: _error,
        help:
            'Lo ves tú y quienes administran la iglesia. La comunidad, solo '
            'si lo decides en «Privacidad».',
      ),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Guardando…' : 'Guardar nombre'),
          ),
          if (widget.onClose case final close?)
            OutlinedButton(
              onPressed: _busy ? null : close,
              child: const Text('Volver'),
            ),
        ],
      ),
    ],
  );
}
