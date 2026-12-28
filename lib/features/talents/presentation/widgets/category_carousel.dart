import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/talent.dart';

/// Cards that slide sideways, one for each area.
class CategoryCarousel extends StatelessWidget {
  const CategoryCarousel({super.key, required this.onChosen});

  final ValueChanged<TalentCategory> onChosen;

  static const _cards = [
    (
      TalentCategory.homeRepair,
      Icons.handyman_outlined,
      'Arreglos, plomería y electricidad',
    ),
    (TalentCategory.food, Icons.bakery_dining_outlined, 'Comidas y repostería'),
    (TalentCategory.education, Icons.menu_book_outlined, 'Clases y refuerzo'),
    (
      TalentCategory.technology,
      Icons.devices_outlined,
      'Computadores, celulares y programas',
    ),
    (TalentCategory.music, Icons.music_note_outlined, 'Instrumentos y canto'),
    (TalentCategory.arts, Icons.palette_outlined, 'Dibujo, diseño y fotos'),
    (
      TalentCategory.health,
      Icons.healing_outlined,
      'Profesionales de la salud',
    ),
    (TalentCategory.care, Icons.elderly_outlined, 'Niños y personas mayores'),
    (TalentCategory.beauty, Icons.content_cut_outlined, 'Cabello, uñas y más'),
    (
      TalentCategory.transport,
      Icons.local_shipping_outlined,
      'Viajes, trasteos y envíos',
    ),
    (
      TalentCategory.business,
      Icons.storefront_outlined,
      'Cuentas y emprendimientos',
    ),
    (TalentCategory.legal, Icons.balance_outlined, 'Trámites y asesoría'),
  ];

  @override
  Widget build(BuildContext context) {
    // The cards reach the edge, so that it is clear there are more.
    final edge = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: edge,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final (index, (category, icon, text)) in _cards.indexed)
                _Card(
                  category: category,
                  icon: icon,
                  text: text,
                  strong: index.isEven,
                  onTap: () => onChosen(category),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.category,
    required this.icon,
    required this.text,
    required this.strong,
    required this.onTap,
  });

  final TalentCategory category;
  final IconData icon;
  final String text;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      width: 160,
      child: Material(
        color: colors.surfaceContainerLowest,
        borderRadius: AppTheme.controlShape,
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 80,
                  color: strong ? colors.secondary : colors.secondaryContainer,
                  child: Icon(
                    icon,
                    size: 40,
                    color: strong
                        ? colors.onSecondary
                        : colors.onSecondaryContainer,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(category.label, style: theme.textTheme.titleMedium),
                      Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
