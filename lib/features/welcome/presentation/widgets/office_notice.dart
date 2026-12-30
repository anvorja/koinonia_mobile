import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/church.dart';
import '../providers/welcome_providers.dart';

/// On the home page, only when the office does not attend today or will not in
/// the next days.
class OfficeNotice extends ConsumerWidget {
  const OfficeNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final near = [
      for (final closure
          in ref.watch(churchProvider).value?.closures ??
              const <OfficeClosure>[])
        if (closure.near) closure,
    ];
    if (near.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: ClosuresCard(
        near,
        action: TextButton(
          onPressed: () => context.go('/primeros-pasos'),
          child: const Text('Ver horario y contactos'),
        ),
      ),
    );
  }
}

class ClosuresCard extends StatelessWidget {
  const ClosuresCard(this.closures, {super.key, this.action});

  final List<OfficeClosure> closures;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final OfficeClosure(:text, :reason) in closures) ...[
            Text(text, style: theme.textTheme.titleMedium),
            if (reason.isNotEmpty) Text(reason),
          ],
          if (action case final action?)
            Align(alignment: Alignment.centerLeft, child: action),
        ],
      ),
    );
  }
}
