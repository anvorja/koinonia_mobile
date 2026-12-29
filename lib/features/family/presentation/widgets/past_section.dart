import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../domain/entities/family.dart';
import '../providers/family_providers.dart';
import 'family_section.dart';

/// Ties that ended and homes this person left.
class PastSection extends StatelessWidget {
  const PastSection({super.key, required this.past});

  final List<PastFamily> past;

  @override
  Widget build(BuildContext context) => FamilySection(
    title: 'Lo que terminó',
    text: 'Se borra solo después de un año.',
    addLabel: null,
    form: (_) => const SizedBox.shrink(),
    children: [
      FamilyPanel(
        children: [
          for (final each in past)
            _PastTile(key: ValueKey(each.id), past: each),
        ],
      ),
    ],
  );
}

class _PastTile extends StatelessWidget {
  const _PastTile({super.key, required this.past});

  final PastFamily past;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final PastFamily(:id, :name, :kind, :since, :until) = past;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          Text(kind?.label ?? 'Hogar donde viviste', style: quiet),
          Text(
            'Del ${formatDate(toChurchTime(since))} '
            'al ${formatDate(toChurchTime(until))}',
            style: quiet,
          ),
          const SizedBox(height: 6),
          ConfirmButton(
            removes: true,
            label: 'Borrar',
            message: kind == null
                ? 'Solo tú lo ves. No se puede recuperar.'
                : 'Se borra para ti y para $name. No se puede recuperar.',
            confirmLabel: 'Sí, borrar',
            onConfirm: () =>
                changeFamily(context, (family) => family.deletePast(id)),
          ),
        ],
      ),
    );
  }
}
