import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../agenda/presentation/providers/events_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

/// Someone the church knows types the code they were given.
class InvitationForm extends ConsumerStatefulWidget {
  const InvitationForm({super.key});

  @override
  ConsumerState<InvitationForm> createState() => _InvitationFormState();
}

class _InvitationFormState extends ConsumerState<InvitationForm> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await ref
          .read(profileRepositoryProvider)
          .acceptInvitation(_code.text);
      auth.replace(account);
      // The agenda now includes what is only for the community.
      container.invalidate(eventsProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Ya eres parte de la comunidad')),
      );
    } on AppFailure catch (failure) {
      _error = failure.details['code'] ?? failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('¿Tienes una invitación?', style: text.titleLarge),
        ),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: Text('Código de invitación', style: text.labelLarge),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: 'Código de invitación',
          child: TextField(
            controller: _code,
            maxLength: 60,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              counterText: '',
              helperMaxLines: 3,
              errorMaxLines: 3,
              helperText:
                  'Te lo da la iglesia y verifica tu cuenta. Tiene 16 letras '
                  'y números.',
              errorText: _error,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: Text(_busy ? 'Revisando…' : 'Usar invitación'),
        ),
      ],
    );
  }
}
