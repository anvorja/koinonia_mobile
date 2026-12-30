import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/hymnal.dart';
import '../providers/hymnal_providers.dart';
import '../widgets/keep_hymnal.dart';

class HymnalPage extends ConsumerStatefulWidget {
  const HymnalPage({super.key});

  @override
  ConsumerState<HymnalPage> createState() => _HymnalPageState();
}

class _HymnalPageState extends ConsumerState<HymnalPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (ref.watch(hymnalProvider)) {
    AsyncData(value: final hymnal?) => ListenableBuilder(
      listenable: _text,
      builder: (context, _) =>
          _Hymns(hymnal: hymnal, text: _text, found: hymnal.search(_text.text)),
    ),
    AsyncData() => const PageBody(
      title: 'Himnario',
      children: [Text('El himnario todavía no está publicado.')],
    ),
    AsyncValue(:final error?, isLoading: false) => PageBody(
      title: 'Himnario',
      children: [
        ErrorNotice(
          error: error,
          onRetry: () => ref.invalidate(hymnalProvider),
        ),
      ],
    ),
    _ => const PageBody(title: 'Himnario', children: [LoadingNotice()]),
  };
}

/// Only builds the rows that are seen: there are more than five hundred.
class _Hymns extends StatelessWidget {
  const _Hymns({required this.hymnal, required this.text, required this.found});

  final Hymnal hymnal;
  final TextEditingController text;
  final List<Hymn> found;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SafeArea(
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text('Himnario', style: theme.textTheme.headlineLarge),
                ),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'Buscar por número o título',
                  controller: text,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    found.length == 1 ? '1 himno' : '${found.length} himnos',
                    style: quiet,
                  ),
                ),
                const SizedBox(height: 8),
                if (found.isEmpty)
                  const Text(
                    'No encontramos ese himno. Prueba con otra palabra del '
                    'título o con su número.',
                  ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverList.separated(
              itemCount: found.length,
              separatorBuilder: (_, _) =>
                  const Divider(indent: 12, endIndent: 12),
              itemBuilder: (context, at) {
                final hymn = found[at];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  leading: SizedBox(
                    width: 36,
                    child: Text(
                      '${hymn.number}',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  title: Text(hymn.title),
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    context.go('/inicio/himnario/${hymn.page}');
                  },
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            sliver: SliverList.list(
              children: [
                KeepHymnal(hymnal),
                const SizedBox(height: 24),
                Text(
                  'Himnario Bautista, con licencia de Casa Bautista de '
                  'Publicaciones y de las demás editoriales titulares para la '
                  'Primera Iglesia Bautista de Cali. Cada himno conserva sus '
                  'créditos y avisos de derechos. No se puede copiar, vender '
                  'ni publicar en otros sitios.',
                  style: quiet,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
