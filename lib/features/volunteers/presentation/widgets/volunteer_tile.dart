import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';

class VolunteerTile extends StatefulWidget {
  const VolunteerTile({
    super.key,
    required this.serviceId,
    required this.volunteer,
    required this.open,
  });

  final String serviceId;
  final Volunteer volunteer;

  /// It still receives people.
  final bool open;

  @override
  State<VolunteerTile> createState() => _VolunteerTileState();
}

class _VolunteerTileState extends State<VolunteerTile> with Attempt {
  void _answer({required bool accepted}) => attempt(
    () => changeVolunteers(
      context,
      (volunteers) => volunteers.answer(
        widget.serviceId,
        widget.volunteer.accountId,
        accepted: accepted,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final volunteer = widget.volunteer;
    final serving = volunteer.status == OfferStatus.assigned;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(volunteer.name, style: theme.textTheme.titleMedium),
          if (volunteer.message case final message?) Text(message),
          Text(
            'Código ${volunteer.code}. '
            '${serving ? 'Sirve desde el' : 'Se ofreció el'} '
            '${formatDate(toChurchTime(volunteer.since))}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!volunteer.cleared)
            const Text(
              'Falta que un pastor autorice a esta persona para esta tarea '
              'delicada. Ya le avisamos.',
            ),
          if (error case final error?) FormError(error),
          if (widget.open)
            if (serving)
              ConfirmButton(
                removes: true,
                label: 'Retirar',
                message:
                    '${volunteer.name} deja de servir aquí y le avisamos. Si '
                    'está en el grupo de WhatsApp, retira también a esta '
                    'persona allí: la aplicación no puede hacerlo.',
                confirmLabel: 'Sí, retirar',
                onConfirm: () => changeVolunteers(
                  context,
                  (volunteers) =>
                      volunteers.dismiss(widget.serviceId, volunteer.accountId),
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (volunteer.cleared)
                    FilledButton(
                      onPressed: busy ? null : () => _answer(accepted: true),
                      child: Text(busy ? 'Un momento…' : 'Aceptar'),
                    ),
                  OutlinedButton(
                    onPressed: busy ? null : () => _answer(accepted: false),
                    child: const Text('No aceptar'),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
