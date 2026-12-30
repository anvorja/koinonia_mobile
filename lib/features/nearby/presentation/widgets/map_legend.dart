import 'package:flutter/material.dart';

/// What each mark means, drawn as on the map.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key, this.home = true, this.point = false});

  final bool home;

  /// Someone chose a place that is not a home.
  final bool point;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (home || point)
          _Mark(
            size: 14,
            fill: colors.onSurface,
            line: colors.onSurface,
            text: point
                ? 'El punto que elegiste. No se guarda.'
                : 'Tu casa. Solo la ves tú.',
          ),
        _Mark(
          size: 20,
          fill: colors.secondary.withValues(alpha: 0.35),
          line: colors.secondary,
          text:
              'Alguien de la comunidad vive por esta zona, no en ese punto '
              'exacto.',
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.size,
    required this.fill,
    required this.line,
    required this.text,
  });

  final double size;
  final Color fill;
  final Color line;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      SizedBox(
        width: 20,
        // As tall as the first line, so the mark stays beside it.
        height: MediaQuery.textScalerOf(context).scale(16) * 1.5,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: line, width: 1.5),
            ),
          ),
        ),
      ),
      Expanded(child: Text(text)),
    ],
  );
}
