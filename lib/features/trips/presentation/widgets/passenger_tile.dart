import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';
import '../trip_labels.dart';

class PassengerTile extends StatefulWidget {
  const PassengerTile({
    super.key,
    required this.tripId,
    required this.passenger,
    required this.open,
  });

  final String tripId;
  final Passenger passenger;
  final bool open;

  @override
  State<PassengerTile> createState() => _PassengerTileState();
}

class _PassengerTileState extends State<PassengerTile> with Attempt {
  void _answer({required bool accepted}) => attempt(
    () => changeTrips(
      context,
      (trips) => trips.answer(
        widget.tripId,
        widget.passenger.accountId,
        accepted: accepted,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passenger = widget.passenger;
    final going = passenger.status == SeatStatus.confirmed;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(passenger.name, style: theme.textTheme.titleMedium),
          Text(
            '${going ? 'Va con' : 'Pide'} ${countPlaces(passenger.places)}',
            style: theme.textTheme.labelLarge,
          ),
          if (passenger.message case final message?) Text(message),
          Text(
            'Código ${passenger.code}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (passenger.phone case final phone?) CallButton(phone),
          if (error case final error?) FormError(error),
          if (widget.open)
            if (going)
              ConfirmButton(
                removes: true,
                label: 'Quitar del viaje',
                message:
                    '${passenger.name} deja de ver el punto de encuentro y le '
                    'avisamos. Si está en el grupo de WhatsApp, retira también '
                    'a esta persona allí: la aplicación no puede hacerlo.',
                confirmLabel: 'Sí, quitar',
                onConfirm: () => changeTrips(
                  context,
                  (trips) => trips.dismiss(widget.tripId, passenger.accountId),
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  FilledButton(
                    onPressed: busy ? null : () => _answer(accepted: true),
                    child: Text(busy ? 'Un momento…' : 'Confirmar'),
                  ),
                  OutlinedButton(
                    onPressed: busy ? null : () => _answer(accepted: false),
                    child: const Text('No hay cupo'),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

/// Opens the phone with the number written. The person decides to call.
class CallButton extends StatelessWidget {
  const CallButton(this.phone, {super.key});

  final String phone;

  @override
  Widget build(BuildContext context) => OutsideButton(
    label: 'Llamar al $phone',
    link: 'tel:$phone',
    failure: 'No pudimos abrir el teléfono.',
  );
}
