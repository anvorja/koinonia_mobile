import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/notice_choice.dart';
import '../providers/notices_providers.dart';

/// What each person keeps off their phones. The bell still shows it.
class NoticeChoicesPage extends ConsumerWidget {
  const NoticeChoicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SubPage(
      title: 'Avisos en tu celular',
      description:
          'Elige qué temas llegan a tus celulares. Los que apagues siguen en '
          'la campana.',
      children: [
        AsyncSection(
          value: ref.watch(noticeChoicesProvider),
          empty: 'No hay temas para elegir.',
          onRetry: () => ref.invalidate(noticeChoicesProvider),
          builder: (choices) => Panel(
            children: [
              for (final choice in choices)
                _ChoiceTile(choice, key: ValueKey(choice.topic)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Algunos no se apagan por tema: los de tu cuenta, las denuncias '
          'urgentes, las visitas que te asignan y los cambios en un encuentro '
          'o un viaje al que vas.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ChoiceTile extends ConsumerStatefulWidget {
  const _ChoiceTile(this.choice, {super.key});

  final NoticeChoice choice;

  @override
  ConsumerState<_ChoiceTile> createState() => _ChoiceTileState();
}

class _ChoiceTileState extends ConsumerState<_ChoiceTile> with Attempt {
  Future<void> _change(bool on) => attempt(() async {
    await ref
        .read(noticesRepositoryProvider)
        .choose(widget.choice.topic, on: on);
    if (!mounted) return;
    ref.invalidate(noticeChoicesProvider);
    // Until then the switch would jump back for a moment.
    try {
      await ref.read(noticeChoicesProvider.future);
    } on Exception {
      // The list itself explains the failure.
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choice = widget.choice;
    return SwitchListTile(
      value: choice.on,
      onChanged: busy ? null : _change,
      title: Text(
        choice.title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            choice.text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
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
