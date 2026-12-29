import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';
import '../trip_labels.dart';
import 'ask_seat.dart';
import 'passenger_tile.dart';
import 'trip_form.dart';

class TripTile extends StatefulWidget {
  const TripTile({super.key, required this.trip, required this.ready});

  final Trip trip;

  /// Nothing is missing to ask for a place.
  final bool ready;

  @override
  State<TripTile> createState() => _TripTileState();
}

class _TripTileState extends State<TripTile> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trip = widget.trip;
    if (_editing) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: TripForm(
          trip: trip,
          onClose: () => setState(() => _editing = false),
        ),
      );
    }
    final last = [
      if (!trip.own && trip.driver != null) 'Conduce ${trip.driver}',
      if (trip.open) describeFree(trip.spots),
    ].join('. ');
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Desde ${trip.sector}', style: theme.textTheme.titleMedium),
          if (describeTrip(trip) case final standing?)
            Text(standing, style: theme.textTheme.labelLarge),
          Text(describeLeaving(trip.leavesAt)),
          Text(
            'Va a: ${trip.event}, que empieza a las '
            '${formatTime(trip.eventStartsAt)}',
          ),
          if (trip.note case final note?) Text(note),
          if (last.isNotEmpty)
            Text(
              last,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (trip.inside case final inside?) ...[
            _Inside(inside, own: trip.own),
            if (inside.chat case final chat?) WhatsAppGroup(chat),
          ],
          if (trip.open)
            if (trip.own)
              ..._driving(theme, trip)
            else if (trip.status == SeatStatus.confirmed ||
                trip.status == SeatStatus.asked)
              _leave(trip)
            else if (trip.status == null &&
                widget.ready &&
                trip.receives &&
                trip.spots > 0)
              AskSeat(trip),
        ],
      ),
    );
  }

  Widget _leave(Trip trip) {
    final going = trip.status == SeatStatus.confirmed;
    return ConfirmButton(
      removes: true,
      label: going ? 'Ya no voy' : 'Retirar lo que pedí',
      message: going
          ? 'Tu cupo queda libre para otra persona y le avisamos a quien '
                'conduce. Si estás en el grupo de WhatsApp, sal también de '
                'allí.'
          : 'Quien conduce deja de verlo. Puedes volver a pedir cupo si queda '
                'alguno.',
      confirmLabel: going ? 'Sí, ya no voy' : 'Sí, retirarlo',
      onConfirm: () => changeTrips(context, (trips) => trips.leave(trip.id)),
    );
  }

  List<Widget> _driving(ThemeData theme, Trip trip) {
    void openPeople() => context.go('/inicio/transporte/${trip.id}');
    return [
      if (trip.waiting > 0)
        Text(
          trip.waiting == 1
              ? '1 persona espera tu respuesta'
              : '${trip.waiting} personas esperan tu respuesta',
          style: theme.textTheme.labelLarge,
        ),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          if (trip.waiting > 0)
            FilledButton(onPressed: openPeople, child: const Text('Personas'))
          else
            OutlinedButton(
              onPressed: openPeople,
              child: const Text('Personas'),
            ),
          if (trip.receives)
            OutlinedButton(
              onPressed: () => setState(() => _editing = true),
              child: const Text('Cambiar'),
            ),
          ConfirmButton(
            removes: true,
            label: 'El viaje terminó',
            message:
                'Se borran el punto de encuentro, los teléfonos y los '
                'mensajes. Lo que compartiste por WhatsApp no se borra: retira '
                'a las personas del grupo, anula el enlace y deja de compartir '
                'tu ubicación.',
            confirmLabel: 'Sí, terminó',
            onConfirm: () => changeTrips(context, (trips) => trips.close(trip)),
          ),
          TextAction(
            label: 'Cancelar el viaje',
            removes: true,
            field: '¿Por qué se cancela?',
            help:
                'Lo leerán quienes iban y quienes pidieron cupo. Si '
                'compartiste un enlace o tu ubicación por WhatsApp, anúlalos '
                'allí.',
            maxLength: 200,
            send: 'Sí, cancelar',
            onSend: (reason) =>
                changeTrips(context, (trips) => trips.cancel(trip, reason)),
          ),
        ],
      ),
    ];
  }
}

/// What nobody else in the community sees.
class _Inside extends StatelessWidget {
  const _Inside(this.inside, {required this.own});

  final InsideTrip inside;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          for (final (label, text) in [
            ('Punto de encuentro', inside.meeting),
            ('Carro', inside.car),
            if (own && inside.phone != null) ('Tu teléfono', inside.phone!),
          ])
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelLarge),
                Text(text),
              ],
            ),
          if (inside.phone case final phone? when !own) CallButton(phone),
          OutsideButton(
            label: 'Cómo llegar',
            link: directionsTo(inside.meeting),
            failure: 'No pudimos abrir el mapa.',
          ),
          const Text('Se abre Google Maps. Koinonía no usa tu ubicación.'),
        ],
      ),
    );
  }
}
