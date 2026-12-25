import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

class ProfileNameForm extends ConsumerStatefulWidget {
  const ProfileNameForm({super.key});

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
      ExcludeSemantics(
        child: Text(
          'Nombre visible',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      const SizedBox(height: 8),
      Semantics(
        label: 'Nombre visible',
        child: TextField(
          controller: _name,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.nickname],
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            counterText: '',
            helperMaxLines: 3,
            helperText:
                'Lo ves tú y quienes administran la iglesia. La comunidad, solo '
                'si lo decides en «Privacidad».',
            errorText: _error,
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(_busy ? 'Guardando…' : 'Guardar nombre'),
      ),
    ],
  );
}
