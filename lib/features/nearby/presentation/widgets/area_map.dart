import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/nearby.dart';

/// What a map shows and what it tells back.
class AreaMapView {
  const AreaMapView({
    required this.style,
    required this.dark,
    required this.start,
    required this.zoom,
    this.home,
    this.found = const [],
    this.selected,
    this.onSelect,
    this.onPlace,
    this.area,
    this.onMove,
    this.onReady,
  });

  final String style;
  final bool dark;
  final Place start;

  /// Where the map goes again each time that this changes.
  final double zoom;

  /// Marked with its name.
  final Place? home;
  final List<Neighbour> found;
  final Place? selected;
  final ValueChanged<Place?>? onSelect;

  /// With it, touching the map chooses a place and not a person.
  final ValueChanged<Place>? onPlace;

  /// What is around a chosen place, drawn under the people.
  final ({Place center, int meters})? area;

  /// The middle of the map and how near it looks.
  final void Function(Place center, double zoom)? onMove;

  /// Moves the map one step nearer or farther.
  final ValueChanged<void Function(int steps)>? onReady;
}

/// What draws a map. The tests have no native views, so they put another one.
final areaMapProvider = Provider<Widget Function(AreaMapView view)>(
  (ref) =>
      (view) => _AreaMap(view: view),
);

class _AreaMap extends StatefulWidget {
  const _AreaMap({required this.view});

  final AreaMapView view;

  @override
  State<_AreaMap> createState() => _AreaMapState();
}

class _AreaMapState extends State<_AreaMap> {
  /// The region of the map that we publish.
  static final _region = LatLngBounds(
    southwest: const LatLng(2.7, -77.6),
    northeast: const LatLng(5.1, -75.6),
  );

  static LatLng _at(Place place) => LatLng(place.latitude, place.longitude);

  static const _isPolygon = [
    '==',
    ['geometry-type'],
    'Polygon',
  ];

  MapLibreMapController? _map;
  bool _drawn = false;

  @override
  void didUpdateWidget(_AreaMap old) {
    super.didUpdateWidget(old);
    final view = widget.view;
    // The new style comes empty, and is drawn when it is ready.
    if (old.view.style != view.style) _drawn = false;
    if (old.view.zoom != view.zoom || old.view.start != view.start) {
      unawaited(
        _map?.moveCamera(
          CameraUpdate.newLatLngZoom(_at(view.start), view.zoom),
        ),
      );
    }
    if (_drawn &&
        (!identical(old.view.found, view.found) ||
            old.view.selected != view.selected)) {
      unawaited(_quietly(() => _map!.setGeoJsonSource('people', _people())));
    }
    if (_drawn && old.view.area != view.area) {
      unawaited(_quietly(() => _map!.setGeoJsonSource('area', _area())));
    }
  }

  /// The style may change, or the page close, while something is being drawn.
  Future<void> _quietly(Future<void> Function() draw) async {
    try {
      await draw();
    } on PlatformException catch (error) {
      debugPrint('Map: ${error.code}');
    }
  }

  Map<String, dynamic> _collection(List<Map<String, dynamic>> features) => {
    'type': 'FeatureCollection',
    'features': features,
  };

  Map<String, dynamic> _feature(Place place, Map<String, Object> properties) =>
      {
        'type': 'Feature',
        'geometry': {
          'type': 'Point',
          'coordinates': [place.longitude, place.latitude],
        },
        'properties': properties,
      };

  Map<String, dynamic> _area() {
    final area = widget.view.area;
    return _collection([
      if (area != null) ...[
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Polygon',
            'coordinates': [
              [
                for (final each in ringAround(area.center, area.meters))
                  [each.longitude, each.latitude],
              ],
            ],
          },
          'properties': const <String, Object>{},
        },
        _feature(area.center, const {}),
      ],
    ]);
  }

  Map<String, dynamic> _people() {
    final counts = <Place, int>{};
    for (final each in widget.view.found) {
      counts.update(each.point, (count) => count + 1, ifAbsent: () => 1);
    }
    return _collection([
      for (final (index, MapEntry(:key, :value)) in counts.entries.indexed)
        _feature(key, {
          'index': index,
          'count': value > 1 ? '$value personas' : '',
          'selected': key == widget.view.selected,
        }),
    ]);
  }

  /// One soft circle for each point, never a pin: it is an area, not a door.
  Future<void> _draw() async {
    final map = _map;
    final home = widget.view.home;
    // Who only chooses a place has nothing drawn on the map.
    if (map == null || home == null && widget.view.onSelect == null) return;
    final dark = widget.view.dark;
    final accent = dark ? '#19e6a2' : '#00754f';
    final text = dark ? '#f2f3f3' : '#0c0d0d';
    final halo = dark ? '#070808' : '#ffffff';
    const chosen = ['get', 'selected'];
    await map.addGeoJsonSource('area', _area());
    await map.addFillLayer(
      'area',
      'area',
      FillLayerProperties(fillColor: text, fillOpacity: 0.08),
      filter: _isPolygon,
      enableInteraction: false,
    );
    await map.addLineLayer(
      'area',
      'area-edge',
      LineLayerProperties(
        lineColor: text,
        lineWidth: 2,
        lineDasharray: const [2, 2],
      ),
      filter: _isPolygon,
      enableInteraction: false,
    );
    await map.addCircleLayer(
      'area',
      'area-center',
      CircleLayerProperties(
        circleColor: text,
        circleRadius: 7,
        circleStrokeColor: halo,
        circleStrokeWidth: 3,
      ),
      filter: const [
        '==',
        ['geometry-type'],
        'Point',
      ],
      enableInteraction: false,
    );
    await map.addGeoJsonSource('people', _people());
    if (home != null) {
      await map.addGeoJsonSource(
        'home',
        _collection([_feature(home, const {})]),
      );
    }
    await map.addCircleLayer(
      'people',
      'people',
      CircleLayerProperties(
        circleColor: ['case', chosen, '#ffd25e', accent],
        circleOpacity: const ['case', chosen, 0.65, 0.35],
        circleStrokeColor: accent,
        circleStrokeWidth: 1.5,
        // About as wide as the margin, once it is wider than a finger.
        circleRadius: const [
          'interpolate',
          ['exponential', 2],
          ['zoom'],
          15,
          14,
          19,
          220,
        ],
      ),
      enableInteraction: false,
    );
    await map.addSymbolLayer(
      'people',
      'people-count',
      SymbolLayerProperties(
        textField: const ['get', 'count'],
        textFont: const ['medium'],
        textSize: 15,
        // Above its circle, where the mark of the own home cannot cover it.
        textAnchor: 'bottom',
        textOffset: const [0, -0.85],
        textAllowOverlap: true,
        textColor: text,
        textHaloColor: halo,
        textHaloWidth: 1.5,
      ),
      enableInteraction: false,
    );
    if (home != null) {
      await map.addCircleLayer(
        'home',
        'home',
        CircleLayerProperties(
          circleColor: text,
          circleRadius: 7,
          circleStrokeColor: halo,
          circleStrokeWidth: 3,
        ),
        enableInteraction: false,
      );
      await map.addSymbolLayer(
        'home',
        'home-name',
        SymbolLayerProperties(
          textField: 'Tu casa',
          textFont: const ['medium'],
          textSize: 14,
          textAnchor: 'top',
          textOffset: const [0, 0.9],
          textAllowOverlap: true,
          textColor: text,
          textHaloColor: halo,
          textHaloWidth: 2,
        ),
        enableInteraction: false,
      );
    }
    _drawn = true;
    // They may have arrived while the layers were being added.
    await map.setGeoJsonSource('people', _people());
    await map.setGeoJsonSource('area', _area());
  }

  Future<void> _choose(Offset point) async {
    final select = widget.view.onSelect;
    if (select == null || !_drawn) return;
    final points = {for (final each in widget.view.found) each.point}.toList();
    final hits = await _map!.queryRenderedFeaturesInRect(
      Rect.fromCenter(center: point, width: 24, height: 24),
      const ['people'],
      null,
    );
    if (!mounted) return;
    final index = switch (hits.firstOrNull) {
      {'properties': {'index': final num index}} => index.toInt(),
      _ => null,
    };
    select(index == null || index >= points.length ? null : points[index]);
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    return MapLibreMap(
      styleString: view.style,
      initialCameraPosition: CameraPosition(
        target: _at(view.start),
        zoom: view.zoom,
      ),
      cameraTargetBounds: CameraTargetBounds(_region),
      minMaxZoomPreference: const MinMaxZoomPreference(8, 19),
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      compassEnabled: false,
      // The credit is written on the map, in MapFrame.
      attributionEnabled: false,
      dragEnabled: false,
      annotationOrder: const [],
      trackCameraPosition: view.onMove != null,
      foregroundLoadColor: view.dark
          ? AppTheme.dark.colorScheme.surfaceContainerHighest
          : AppTheme.light.colorScheme.surfaceContainerHighest,
      // Inside the map, the finger moves the map and not the page.
      gestureRecognizers: {
        Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
      },
      onMapCreated: (map) {
        _map = map;
        view.onReady?.call(
          (steps) => unawaited(
            map.animateCamera(CameraUpdate.zoomBy(steps.toDouble())),
          ),
        );
      },
      onStyleLoadedCallback: () => unawaited(_quietly(_draw)),
      onCameraMove: (camera) => widget.view.onMove?.call(
        Place(camera.target.latitude, camera.target.longitude),
        camera.zoom,
      ),
      onMapClick: (point, at) => switch (widget.view.onPlace) {
        final place? => place(Place(at.latitude, at.longitude)),
        null => unawaited(_choose(Offset(point.x, point.y))),
      },
    );
  }
}
