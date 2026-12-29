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

  List<Widget> _people(BuildContext context, Neighbours result) {
    final found = result.found;
    final area = around(found);
    return [
      MapFrame(
        label: 'Mapa de personas de la comunidad. La lista tiene lo mismo.',
        height: (MediaQuery.sizeOf(context).height * 0.45).clamp(260, 400),
        view: (style, dark, size, onReady) => AreaMapView(
          style: style,
          dark: dark,
          start: area.center,
          zoom: zoomAround(
            area.meters,
            size.shortestSide,
            area.center.latitude,
          ),
          found: found,
          selected: _selected,
          onSelect: _select,
          onReady: onReady,
        ),
      ),
      const SizedBox(height: 16),
      const MapLegend(home: false),
      const SizedBox(height: 24),
      SectionTitle(
        found.length == 1 ? '1 persona' : '${found.length} personas',
      ),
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
          for (final each in found)
            if (each.answersTo(_words.text)) each,
        ],
        selected: _selected,
      ),
      if (result.more)
        const Text('Hay más personas de las que caben en esta lista.'),
    ];
  }
}
