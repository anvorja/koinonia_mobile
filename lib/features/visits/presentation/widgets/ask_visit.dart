import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/consent_tile.dart';
import '../../../privacy/presentation/widgets/policy_button.dart';
import '../providers/visits_providers.dart';

/// Asks for a visit. What is missing is completed here, without going to
/// another page.
class AskVisit extends ConsumerWidget {
  const AskVisit({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(ownDataProvider);
    final privacy = ref.watch(privacyProvider);
    final (data, choices) = (own.value, privacy.value);
    if (data == null || choices == null) {
      final error = own.error ?? privacy.error;
      return error != null && !own.isLoading && !privacy.isLoading
          ? ErrorNotice(
              error: error,
              onRetry: () => ref
                ..invalidate(ownDataProvider)
                ..invalidate(privacyProvider),
            )
          : const LoadingNotice();
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        const Text(
          'Si estás pasando por una enfermedad, una pérdida o un momento '
          'difícil, alguien puede ir a verte. No hace falta que escribas el '
          'motivo.',
        ),
        if (choices.isGiven(Purpose.personalData))
          _Where(address: data.personal?.address ?? data.official?.address)
        else ...[
          const Text('Para saber a dónde ir, primero danos permiso.'),
          Panel(
            children: [
              for (final choice in choices.choices)
                if (choice.purpose == Purpose.personalData)
                  ConsentTile(privacy: choices, choice: choice),
            ],
          ),
          const PolicyButton(),
        ],
        Text(
          'En una emergencia, llama primero al 123.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Where extends StatefulWidget {
  const _Where({required this.address});

  final String? address;

  @override
  State<_Where> createState() => _WhereState();
}

class _WhereState extends State<_Where> with Attempt {
  late final _written = TextEditingController(text: widget.address);
  bool _changing = false;

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  Future<void> _ask({required bool writing}) async {
    FocusScope.of(context).unfocus();
    await attempt(
      () => askForVisit(context, address: writing ? _written.text : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final known = widget.address;
    final writing = _changing || known == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (writing)
          LabeledField(
            label: '¿A qué dirección vamos?',
            controller: _written,
            maxLength: 160,
            autofillHints: const [AutofillHints.fullStreetAddress],
            help:
                'Queda guardada en «Tus datos». La ven la oficina y quien vaya '
                'a tu casa, nunca la comunidad.',
          )
        else ...[
          const Text('Iremos a esta dirección:'),
          const SizedBox(height: 4),
          Text(known, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'La ven la oficina y quien vaya a tu casa.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            ValueListenableBuilder(
              valueListenable: _written,
              builder: (_, value, _) => FilledButton(
                onPressed: busy || (writing && value.text.trim().isEmpty)
                    ? null
                    : () => _ask(writing: writing),
                child: Text(busy ? 'Enviando…' : 'Quiero que me visiten'),
              ),
            ),
            if (!writing)
              OutlinedButton(
                onPressed: busy ? null : () => setState(() => _changing = true),
                child: const Text('Cambiar dirección'),
              )
            else if (known != null)
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () {
                        _written.text = known;
                        setState(() => _changing = false);
                      },
                child: const Text('Volver'),
              ),
          ],
        ),
      ],
    );
  }
}
