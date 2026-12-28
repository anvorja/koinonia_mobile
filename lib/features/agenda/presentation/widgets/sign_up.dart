import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/church_event.dart';
import '../providers/events_providers.dart';

/// Only for an event that takes people, or where this person has a place.
class SignUp extends ConsumerStatefulWidget {
  const SignUp(this.event, {super.key});

  final ChurchEvent event;

  @override
  ConsumerState<SignUp> createState() => _SignUpState();
}

class _SignUpState extends ConsumerState<SignUp> with Attempt {
  SignUpNeed? _need;

  Future<void> _change({required bool going}) async {
    final repository = ref.read(eventsRepositoryProvider);
    setState(() => _need = null);
    await attempt(() async {
      if (going) {
        // They may come back from giving what was missing.
        final own = await ref.refresh(ownSignUpsProvider.future);
        if (own?.need case final need?) {
          if (mounted) setState(() => _need = need);
          return;
        }
      }
      try {
        await (going
            ? repository.signUp(widget.event.id)
            : repository.leave(widget.event.id));
      } finally {
        // Good or bad, the places left may be others.
        if (mounted) {
          ref
            ..invalidate(ownSignUpsProvider)
            ..invalidate(eventsProvider);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = widget.event;
    final account = ref.watch(authControllerProvider);
    final own = ref.watch(ownSignUpsProvider).value;
    final signedUp = own?.events.contains(event.id) ?? false;
    if (event.cancelled || !event.open && !signedUp) {
      return const SizedBox.shrink();
    }
    final visitor = account.hasValue && account.value == null;
    final full = event.spots == 0;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (signedUp)
            Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
                Expanded(
                  child: Text(
                    'Ya te inscribiste',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            )
          else if (event.spots case final spots?)
            Text(
              switch (spots) {
                0 => 'Ya no quedan cupos.',
                1 => 'Queda 1 cupo.',
                _ => 'Quedan $spots cupos.',
              },
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (_need case final need? when !signedUp) _Need(need),
          if (error case final error?) FormError(error),
          if (signedUp)
            _button('Ya no voy', () => _change(going: false), quiet: true)
          else if (!full && visitor)
            _button(
              'Ingresar para inscribirte',
              () => attempt(ref.read(authControllerProvider.notifier).signIn),
              quiet: true,
            )
          else if (!full && own != null)
            _button('Inscribirme', () => _change(going: true)),
        ],
      ),
    );
  }

  Widget _button(String label, VoidCallback onPressed, {bool quiet = false}) {
    final action = busy ? null : onPressed;
    final text = Text(busy ? 'Un momento…' : label);
    return Semantics(
      label: '$label: ${widget.event.title}',
      button: true,
      enabled: !busy,
      excludeSemantics: true,
      onTap: action,
      child: quiet
          ? OutlinedButton(onPressed: action, child: text)
          : FilledButton(onPressed: action, child: text),
    );
  }
}

/// What is missing, and where it is done.
class _Need extends StatelessWidget {
  const _Need(this.need);

  final SignUpNeed need;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      SignUpNeed.name => (
        'Para inscribirte, primero escribe tu nombre.',
        'Ir a Perfil',
        '/perfil',
      ),
      SignUpNeed.consent => (
        'Para inscribirte, primero activa «Guardar mis datos».',
        'Ir a Privacidad',
        '/perfil/privacidad',
      ),
      SignUpNeed.adult => (
        'La inscripción es para mayores de edad. Escribe tu fecha de '
            'nacimiento.',
        'Ir a Tus datos',
        '/perfil/datos',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(liveRegion: true, child: Text(text)),
        TextButton(onPressed: () => context.go(path), child: Text(label)),
      ],
    );
  }
}
