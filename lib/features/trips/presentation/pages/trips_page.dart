import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../volunteers/presentation/widgets/need_notice.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';
import '../widgets/trip_form.dart';
import '../widgets/trip_tile.dart';

class TripsPage extends ConsumerStatefulWidget {
  const TripsPage({super.key});

  @override
  ConsumerState<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends ConsumerState<TripsPage> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(tripBoardProvider);
    final board = value.value;
    final need = board?.need;
    final watching = ref.watch(watchingProvider);
    return SubPage(
      title: 'Transporte',
      description:
          'Vamos juntos a los encuentros. Pide un cupo en el carro de alguien '
          'de la comunidad.',
      onRefresh: () async => ref.invalidate(tripBoardProvider),
      children: [
        const WatchNotice(),
        if (need != null && !watching)
          VolunteerNeedNotice(need, purpose: 'viajar con otras personas'),
        AsyncSection<Trip>(
          value: value.whenData((board) => board.trips),
          empty:
              'Por ahora no hay viajes publicados. Vuelve a mirar unos días '
              'antes del encuentro.',
          onRetry: () => ref.invalidate(tripBoardProvider),
          builder: (trips) => Panel(
            children: [
              for (final trip in trips)
                TripTile(
                  key: ValueKey('${trip.id}-${trip.version}'),
                  trip: trip,
                  ready: need == null && !watching,
                ),
            ],
          ),
        ),
        if (board != null && need == null && !watching) ...[
          const SizedBox(height: 28),
          const SectionTitle('¿Tienes carro?'),
          if (_writing)
            TripForm(
              events: board.events,
              onClose: () => setState(() => _writing = false),
            )
          else if (!board.driving)
            const Text(
              'Para llevar a otras personas, un pastor debe autorizarte. Habla '
              'con él y dale tu código, que está en tu Perfil.',
            )
          else if (board.events.isEmpty)
            const Text(
              'Cuando haya encuentros en la agenda podrás ofrecer tu carro.',
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.go,
                  foregroundColor: AppTheme.onGo,
                ),
                onPressed: () => setState(() => _writing = true),
                child: const Text('Ofrecer mi carro'),
              ),
            ),
        ],
        const SizedBox(height: 28),
        const Text(
          'Antes de subir, revisa que el carro y la persona sean los que dice '
          'el viaje. Si algo te incomoda, no subas y cuéntanos. En una '
          'emergencia, llama al 123.',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.go('/perfil/seguridad'),
            child: const Text('Ir a Seguridad'),
          ),
        ),
      ],
    );
  }
}
