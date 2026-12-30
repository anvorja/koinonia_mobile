import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/nearby.dart';
import '../providers/nearby_providers.dart';
import 'area_map.dart';
import 'map_frame.dart';
import 'map_legend.dart';
import 'neighbour_list.dart';
import 'range_choice.dart';

class NeighbourSearch extends ConsumerStatefulWidget {
  const NeighbourSearch({super.key, required this.home});

  final Place home;

  @override
  ConsumerState<NeighbourSearch> createState() => _NeighbourSearchState();
}

class _NeighbourSearchState extends ConsumerState<NeighbourSearch> {
  static const _nobody = <Neighbour>[];

  final _words = TextEditingController();
  Closeness _within = Closeness.oneKm;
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
    final value = ref.watch(neighboursProvider(_within));
    final result = value.value;
    final found = result?.found ?? _nobody;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RangeChoice(
          value: _within,
          onChanged: (each) => setState(() {
            _within = each;
            _selected = null;
          }),
        ),
        const SizedBox(height: 20),
        MapFrame(
          label: 'Mapa de quienes viven cerca. La lista tiene lo mismo.',
          height: (MediaQuery.sizeOf(context).height * 0.45).clamp(260, 400),
          view: (style, dark, size, onReady) => AreaMapView(
            style: style,
            dark: dark,
            start: widget.home,
            zoom: _within.zoomFor(size.shortestSide, widget.home.latitude),
            home: widget.home,
            found: found,
            selected: _selected,
            onSelect: _select,
            onReady: onReady,
          ),
        ),
        const SizedBox(height: 16),
        const MapLegend(),
        const SizedBox(height: 24),
        const SectionTitle('Lista de personas'),
        if (found.isNotEmpty)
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
        if (result == null)
          value.hasError && !value.isLoading
              ? ErrorNotice(
                  error: value.error!,
                  onRetry: () => ref.invalidate(neighboursProvider(_within)),
                )
              : const LoadingNotice()
        else if (found.isEmpty)
          const Text(
            'Nadie aparece a esta distancia. Prueba con una mayor, o invita a '
            'tus vecinos de la iglesia a aparecer.',
          )
        else
          NeighbourList(
            found: [
              for (final each in found)
                if (each.answersTo(_words.text)) each,
            ],
            selected: _selected,
          ),
        if (result?.more ?? false)
          const Text(
            'Hay más personas. Elige una distancia menor para verlas.',
          ),
      ],
    );
  }
}
