import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/nearby.dart';
import '../providers/nearby_providers.dart';
import '../widgets/area_map.dart';
import '../widgets/map_frame.dart';
import '../widgets/map_legend.dart';
import '../widgets/neighbour_list.dart';
import '../widgets/range_choice.dart';

/// Everyone who chose to appear, for who watches over the community and is not
/// on the map.
class EveryonePage extends StatelessWidget {
  const EveryonePage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Cerca de Ti',
    allowed: (account) => account.technical && !account.secondFactorNeeded,
    builder: (_) => const _Everyone(),
  );
}

class _Everyone extends ConsumerStatefulWidget {
  const _Everyone();

  @override
  ConsumerState<_Everyone> createState() => _EveryoneState();
}

class _EveryoneState extends ConsumerState<_Everyone> {
  final _words = TextEditingController();
  Place? _selected;
  Place? _center;
  Closeness _within = Closeness.halfKm;
  bool _around = false;

  @override
  void initState() {
    super.initState();
    _words.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _select(Place? point) => setState(() => _selected = point);

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(everyoneProvider);
    final result = value.value;
    return SubPage(
      title: 'Cerca de Ti',
      description:
          'Quienes aceptaron aparecer en el mapa. Ves un punto aproximado, '
          'nunca la casa. Tú no apareces.',
      onRefresh: () async => ref.invalidate(everyoneProvider),
      children: [
        if (result == null)
          value.hasError && !value.isLoading
              ? ErrorNotice(
                  error: value.error!,
                  onRetry: () => ref.invalidate(everyoneProvider),
                )
              : const LoadingNotice()
        else if (result.found.isEmpty)
          const Text('Nadie ha aceptado aparecer todavía.')
        else
          ..._people(context, result),
      ],
    );
  }

  void _change({bool? around, Closeness? within, Place? center}) =>
      setState(() {
        _around = around ?? _around;
        _within = within ?? _within;
        _center = center ?? _center;
        _selected = null;
      });

  List<Widget> _people(BuildContext context, Neighbours result) {
    final everyone = result.found;
    final city = around(everyone);
    final center = _around ? _center : null;
    final near = center == null
        ? everyone
        : nearTo(everyone, center, _within.meters);
    final waiting = _around && center == null;
    final count = near.length == 1 ? '1 persona' : '${near.length} personas';
    return [
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _Mode(
            label: 'Toda la comunidad',
            chosen: !_around,
            onPressed: () => _change(around: false),
          ),
          _Mode(
            label: 'Alrededor de un punto',
            chosen: _around,
            onPressed: () => _change(around: true),
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (_around) ...[
        RangeChoice(
          value: _within,
          label: (each) => each.distance,
          onChanged: (each) => _change(within: each),
        ),
        const SizedBox(height: 12),
        // Beside the map, so touching it shows the answer without scrolling.
        Semantics(
          liveRegion: true,
          child: Text(
            waiting
                ? 'Toca un lugar del mapa para contar quién vive cerca.'
                : '$count a menos de ${_within.distance}',
            style: waiting ? null : Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (!waiting) const Text('Toca otro lugar para mover el punto.'),
        const SizedBox(height: 16),
      ],
      MapFrame(
        label: 'Mapa de personas de la comunidad. La lista tiene lo mismo.',
        height: (MediaQuery.sizeOf(context).height * 0.45).clamp(260, 400),
        view: (style, dark, size, onReady) => AreaMapView(
          style: style,
          dark: dark,
          start: center ?? city.center,
          zoom: center == null
              ? zoomAround(city.meters, size.shortestSide, city.center.latitude)
              : _within.zoomFor(size.shortestSide, center.latitude),
          found: everyone,
          selected: _selected,
          onSelect: _select,
          onPlace: _around ? (place) => _change(center: place) : null,
          area: center == null
              ? null
              : (center: center, meters: _within.meters),
          onReady: onReady,
        ),
      ),
      const SizedBox(height: 16),
      MapLegend(home: false, point: center != null),
      const SizedBox(height: 24),
      if (!waiting) ...[
        SectionTitle(center == null ? count : 'Lista de personas'),
        ..._list(near, center),
      ],
      if (result.more)
        const Text('Hay más personas de las que caben en esta lista.'),
    ];
  }

  List<Widget> _list(List<Neighbour> near, Place? center) => [
    if (near.isEmpty)
      const Text(
        'Nadie aparece a esta distancia. Prueba con una mayor o toca otro '
        'lugar.',
      )
    else ...[
      LabeledField(
        label: 'Buscar por nombre o barrio',
        controller: _words,
        capitalization: TextCapitalization.words,
        autocorrect: false,
      ),
      if (_selected != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: OutlinedButton(
            onPressed: () => _select(null),
            child: const Text('Ver a todos'),
          ),
        ),
      NeighbourList(
        found: [
          for (final each in near)
            if (each.answersTo(_words.text)) each,
        ],
        selected: _selected,
      ),
    ],
    if (center != null)
      const Text(
        'Cada persona se ve en un punto aproximado, así que en el borde la '
        'cuenta puede variar un poco.',
      ),
  ];
}

class _Mode extends StatelessWidget {
  const _Mode({
    required this.label,
    required this.chosen,
    required this.onPressed,
  });

  final String label;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    child: chosen
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton(onPressed: onPressed, child: Text(label)),
  );
}
