import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../domain/entities/family.dart';
import '../providers/family_providers.dart';
import 'family_section.dart';
import 'minor_form.dart';

class MinorsSection extends StatelessWidget {
  const MinorsSection({super.key, required this.family});

  final Family family;

  @override
  Widget build(BuildContext context) => FamilySection(
    title: 'Menores que representas',
    text:
        'La iglesia revisa el documento antes de mostrarte su ficha. Termina '
        'el día en que cumple 18 años.',
    addLabel: family.ready ? 'Agregar menor' : null,
    form: (close) => MinorForm(onClose: close),
    children: [
      FamilyPanel(
        children: [
          for (final minor in family.minors)
            _MinorTile(key: ValueKey(minor.id), minor: minor),
        ],
      ),
    ],
  );
}

class _MinorTile extends StatelessWidget {
  const _MinorTile({super.key, required this.minor});

  final Minor minor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Minor(:id, :legalName, :status) = minor;
    final confirmed = status == MinorStatus.confirmed;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(legalName, style: theme.textTheme.titleMedium),
          Text('Nació el ${formatDate(minor.birthDate)}'),
          if (minor.attendingSince case final day?)
            Text('Asiste desde el ${formatDate(day)}'),
          if (minor.baptizedOn case final day?)
            Text('Bautismo: ${formatDate(day)}'),
          Text(
            'Tú eres: ${TieKind.ofMinor[minor.kind] ?? minor.kind.label}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!confirmed)
            Text(
              status == MinorStatus.open
                  ? 'Lleva a la secretaría el documento que lo demuestra, como '
                        'el registro civil o la sentencia. No guardamos copia.'
                  : 'La iglesia no pudo confirmarlo: ${minor.answer}',
              style: theme.textTheme.labelLarge,
            ),
          const SizedBox(height: 6),
          ConfirmButton(
            removes: true,
            label: switch (status) {
              MinorStatus.open => 'Cancelar solicitud',
              MinorStatus.confirmed => 'Dejar de representar',
              MinorStatus.rejected => 'Borrar',
            },
            message: confirmed
                ? 'Ya no verás la ficha de $legalName y saldrá del hogar si lo '
                      'agregaste. La iglesia conserva la ficha. Para borrarla, '
                      'pídelo en «Tus datos».'
                : 'Borraremos lo que escribiste de $legalName.',
            confirmLabel: 'Sí, continuar',
            onConfirm: () =>
                changeFamily(context, (family) => family.withdrawMinor(id)),
          ),
        ],
      ),
    );
  }
}
