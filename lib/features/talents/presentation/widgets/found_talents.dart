import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/talent.dart';
import '../providers/talents_providers.dart';
import 'talent_facts.dart';

/// Grows page by page. Give it a key with the filters to start again.
class FoundTalents extends StatefulWidget {
  const FoundTalents({super.key, required this.filters});

  final TalentFilters filters;

  @override
  State<FoundTalents> createState() => _FoundTalentsState();
}

class _FoundTalentsState extends State<FoundTalents> {
  final _starts = <String?>[null];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      for (final start in _starts)
        _Page(
          key: ValueKey(start),
          filters: widget.filters,
          start: start,
          onMore: start == _starts.last
              ? (next) => setState(() => _starts.add(next))
              : null,
        ),
    ],
  );
}

class _Page extends ConsumerWidget {
  const _Page({
    super.key,
    required this.filters,
    required this.start,
    required this.onMore,
  });

  final TalentFilters filters;
  final String? start;

  /// Only the last page can go on.
  final ValueChanged<String>? onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = talentSearchProvider((filters, start));
    final value = ref.watch(provider);
    final page = value.value;
    if (page == null) {
      return value.hasError && !value.isLoading
          ? ErrorNotice(
              error: value.error!,
              onRetry: () => ref.invalidate(provider),
            )
          : const LoadingNotice();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        if (page.found.isNotEmpty)
          Panel(children: [for (final item in page.found) _Item(item: item)])
        else if (onMore != null)
          Text(
            page.next != null
                ? 'Aún no encontramos a nadie. Puedes seguir buscando.'
                : start != null
                ? 'No hay más personas.'
                : filters == noFilters
                ? 'Todavía nadie muestra sus talentos. Puedes ser la primera '
                      'persona.'
                : 'No encontramos a nadie con esos filtros. Prueba con menos.',
          ),
        if ((page.next, onMore) case (final next?, final more?))
          OutlinedButton(
            onPressed: () => more(next),
            child: const Text('Ver más'),
          ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.item});

  final FoundTalent item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = item.neighborhood;
    return InkWell(
      onTap: () => context.push('/talentos/personas/${item.accountId}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  TalentFacts(talent: item.talent),
                  Text(
                    place == null ? item.name : '${item.name}, barrio $place',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
