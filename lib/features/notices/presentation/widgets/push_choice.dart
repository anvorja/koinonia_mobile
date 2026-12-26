import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../providers/push_providers.dart';

/// Each person decides on each phone, and may change their mind.
class PushChoice extends ConsumerStatefulWidget {
  const PushChoice({super.key});

  @override
  ConsumerState<PushChoice> createState() => _PushChoiceState();
}

class _PushChoiceState extends ConsumerState<PushChoice> {
  bool _working = false;
  String? _problem;

  Future<void> _change({required bool on}) async {
    setState(() {
      _working = true;
      _problem = null;
    });
    String? problem;
    try {
      final push = ref.read(pushRepositoryProvider);
      if (!on) {
        await push.turnOff();
      } else if (!await push.turnOn()) {
        problem =
            'Tu celular no permite los avisos de Koinonía. Actívalos en los '
            'ajustes del celular y vuelve a intentarlo.';
      }
    } on AppFailure catch (failure) {
      problem = failure.message;
    } on Exception {
      problem = 'No pudimos activarlos. Inténtalo de nuevo en unos minutos.';
    }
    if (!mounted) return;
    ref.invalidate(pushOnProvider);
    setState(() {
      _working = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(pushOnProvider).value;
    if (on == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            on
                ? 'Los avisos llegan a este celular.'
                : 'Recíbelos en este celular aunque la app esté cerrada. '
                      'Google los entrega, y nunca dicen de quién se trata.',
            style: theme.textTheme.bodyMedium,
          ),
          OutlinedButton(
            onPressed: _working ? null : () => _change(on: !on),
            child: Text(on ? 'Desactivar en este celular' : 'Activar avisos'),
          ),
          if (_problem case final problem?)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
