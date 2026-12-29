import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../office/presentation/pages/published_prayers_page.dart';
import '../../domain/entities/prayer.dart';
import '../providers/prayer_providers.dart';
import '../widgets/shared_prayer_tile.dart';

class PrayerPage extends ConsumerWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    if (account?.technical ?? false) return const PublishedPrayersPage();
    final member = account?.communityAccess == true;
    return SubPage(
      title: 'Oración',
      description:
          'Lo que la comunidad y tus grupos piden que llevemos en oración.',
      onRefresh: member
          ? () async => ref.invalidate(prayerBoardProvider)
          : null,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => context.go('/inicio/oracion/mias'),
            child: const Text('Tus peticiones'),
          ),
        ),
        const SizedBox(height: 24),
        if (member)
          const _Board()
        else
          const Text(
            'Las peticiones de la comunidad se abren cuando la iglesia '
            'verifica tu cuenta. Mientras tanto, en «Tus peticiones» puedes '
            'escribirles a los pastores.',
          ),
      ],
    );
  }
}

class _Board extends ConsumerStatefulWidget {
  const _Board();

  @override
  ConsumerState<_Board> createState() => _BoardState();
}

class _BoardState extends ConsumerState<_Board> with Attempt {
  bool _onlySaved = false;

  Future<void> _remind(bool wanted) {
    final container = ProviderScope.containerOf(context, listen: false);
    return attempt(
      () => changePrayers(
        container,
        () => ref.read(prayerRepositoryProvider).remind(wanted: wanted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(prayerBoardProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (label, saved) in const [
              ('Todas', false),
              ('Mi lista', true),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _onlySaved == saved,
                onSelected: (_) => setState(() => _onlySaved = saved),
              ),
          ],
        ),
        const SizedBox(height: 16),
        AsyncSection<SharedPrayer>(
          value: value.whenData(
            (board) => [
              for (final prayer in board.prayers)
                if (prayer.saved || !_onlySaved) prayer,
            ],
          ),
          empty: _onlySaved
              ? 'Tu lista está vacía. Guarda las peticiones por las que '
                    'quieres orar.'
              : 'Ahora no hay peticiones.',
          onRetry: () => ref.invalidate(prayerBoardProvider),
          builder: (prayers) => Panel(
            children: [
              for (final prayer in prayers)
                SharedPrayerTile(key: ValueKey(prayer.id), prayer: prayer),
            ],
          ),
        ),
        if (value.value case final board?) ...[
          const SizedBox(height: 28),
          const SectionTitle('Tu lista es privada'),
          const Text(
            'Nadie sabe qué guardas, ni quien escribió la petición ni los '
            'pastores.',
          ),
          const SizedBox(height: 8),
          CheckField(
            label: 'Recordarme los lunes',
            help: 'Un aviso a la semana, solo si tienes peticiones guardadas.',
            value: board.reminded,
            onChanged: _remind,
          ),
          if (error case final error?) FormError(error),
        ],
      ],
    );
  }
}
