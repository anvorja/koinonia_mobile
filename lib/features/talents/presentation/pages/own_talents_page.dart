import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../providers/talents_providers.dart';
import '../widgets/own_talent_tile.dart';
import '../widgets/talent_form.dart';

class OwnTalentsPage extends ConsumerStatefulWidget {
  const OwnTalentsPage({super.key});

  @override
  ConsumerState<OwnTalentsPage> createState() => _OwnTalentsPageState();
}

class _OwnTalentsPageState extends ConsumerState<OwnTalentsPage> {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(ownTalentsProvider);
    final own = value.value;
    final theme = Theme.of(context);
    return SubPage(
      title: 'Tus talentos',
      description:
          'Lo que sabes hacer y lo que te gusta. Tú decides si la comunidad lo '
          've.',
      children: [
        if (own == null)
          value.hasError && !value.isLoading
              ? ErrorNotice(
                  error: value.error!,
                  onRetry: () => ref.invalidate(ownTalentsProvider),
                )
              : const LoadingNotice()
        else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: AppTheme.panelShape,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  own.shown
                      ? 'La comunidad los ve y puede pedirte contacto.'
                      : 'Ahora nadie de la comunidad los ve. Para mostrarlos, '
                            'activa «Mostrar mis talentos».',
                ),
                OutlinedButton(
                  onPressed: () => context.go('/perfil/privacidad'),
                  child: const Text('Privacidad'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          if (_adding)
            TalentForm(onClose: () => setState(() => _adding = false))
          else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => setState(() => _adding = true),
                child: const Text('Agregar'),
              ),
            ),
          const SizedBox(height: 32),
          if (own.talents.isNotEmpty)
            Panel(
              children: [
                for (final talent in own.talents)
                  OwnTalentTile(key: ValueKey(talent.id), talent: talent),
              ],
            )
          else if (!_adding)
            const Text(
              'Todavía no has agregado ninguno. Puede ser tu profesión, un '
              'oficio, un instrumento o algo que te gustaría hacer.',
            ),
        ],
      ],
    );
  }
}
