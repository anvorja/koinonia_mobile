import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/nearby.dart';
import '../providers/nearby_providers.dart';
import 'area_map.dart';
import 'map_frame.dart';

/// The mark stays in the middle and the map moves.
class HomePicker extends StatefulWidget {
  const HomePicker({
    super.key,
    required this.home,
    required this.onDone,
    this.onCancel,
  });

  final Place? home;
  final VoidCallback onDone;
  final VoidCallback? onCancel;

  @override
  State<HomePicker> createState() => _HomePickerState();
}

class _HomePickerState extends State<HomePicker> with Attempt {
  static const _city = Place(3.4372, -76.5225);

  /// From here the streets have their names.
  static const _nearEnough = 16;

  late final _start = widget.home ?? _city;
  late final double _zoom = widget.home == null ? 12 : 17;
  late Place _center = _start;
  late bool _near = _zoom >= _nearEnough;

  void _moved(Place center, double zoom) {
    _center = center;
    final near = zoom >= _nearEnough;
    if (near != _near && mounted) setState(() => _near = near);
  }

  Future<void> _save() async {
    final home = _center;
    final done = await attempt(
      () => changeHome(context, (nearby) => nearby.markHome(home)),
    );
    if (done && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mueve el mapa hasta que la marca quede sobre tu casa. Busca primero '
          'tu barrio y luego acércate a tu calle.',
        ),
        const SizedBox(height: 16),
        MapFrame(
          label: 'Mapa para marcar tu casa',
          height: (MediaQuery.sizeOf(context).height * 0.5).clamp(280, 440),
          // Its tip is what points at the home.
          mark: Transform.translate(
            offset: const Offset(0, -20),
            child: Icon(
              Icons.location_on,
              size: 48,
              color: colors.secondary,
              shadows: [Shadow(color: colors.surface, blurRadius: 6)],
            ),
          ),
          view: (style, dark, _, onReady) => AreaMapView(
            style: style,
            dark: dark,
            start: _start,
            zoom: _zoom,
            onMove: _moved,
            onReady: onReady,
          ),
        ),
        const SizedBox(height: 16),
        if (!_near)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Acércate más para ver el nombre de tu calle.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed: busy || !_near ? null : _save,
              child: Text(busy ? 'Guardando…' : 'Vivo aquí'),
            ),
            if (widget.onCancel case final cancel?)
              OutlinedButton(
                onPressed: busy ? null : cancel,
                child: const Text('Volver'),
              ),
          ],
        ),
      ],
    );
  }
}
