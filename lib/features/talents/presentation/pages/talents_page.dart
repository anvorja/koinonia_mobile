import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/talent.dart';
import '../providers/talents_providers.dart';
import '../widgets/found_talents.dart';
import '../widgets/talent_filters.dart';

class TalentsPage extends ConsumerStatefulWidget {
  const TalentsPage({super.key});

  @override
  ConsumerState<TalentsPage> createState() => _TalentsPageState();
}

class _TalentsPageState extends ConsumerState<TalentsPage> {
  TalentFilters _filters = noFilters;

  @override
  Widget build(BuildContext context) => PageBody(
    title: 'Talentos',
    description:
        'Encuentra en la comunidad a quien sabe hacer lo que necesitas.',
    onRefresh: () async => ref.invalidate(talentSearchProvider),
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          OutlinedButton(
            onPressed: () => context.push('/talentos/contactos'),
            child: const Text('Contactos'),
          ),
          OutlinedButton(
            onPressed: () => context.push('/talentos/tuyos'),
            child: const Text('Tus talentos'),
          ),
        ],
      ),
      const SizedBox(height: 32),
      TalentFilterForm(
        onSearch: (filters) => setState(() => _filters = filters),
      ),
      const SizedBox(height: 32),
      FoundTalents(key: ValueKey(_filters), filters: _filters),
      const SizedBox(height: 24),
      Text(
        'Solo aparecen quienes deciden mostrarse. La iglesia no garantiza la '
        'calidad del trabajo: acuerden antes las condiciones y el pago.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
