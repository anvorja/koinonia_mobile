import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../providers/nearby_providers.dart';
import 'area_map.dart';

/// The place of a map in a page, with its buttons and its credit.
class MapFrame extends ConsumerStatefulWidget {
  const MapFrame({
    super.key,
    required this.label,
    required this.height,
    required this.view,
    this.mark,
  });

  final String label;
  final double height;
  final AreaMapView Function(
    String style,
    bool dark,
    Size size,
    ValueChanged<void Function(int steps)> onReady,
  )
  view;

  /// Stays in the middle while the map moves.
  final Widget? mark;

  @override
  ConsumerState<MapFrame> createState() => _MapFrameState();
}

// Kept alive so that scrolling the page does not start the map again.
class _MapFrameState extends ConsumerState<MapFrame>
    with AutomaticKeepAliveClientMixin {
  void Function(int steps)? _zoom;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final value = ref.watch(mapStyleProvider(dark));
    final style = value.value;
    if (style == null && value.hasError && !value.isLoading) {
      return ErrorNotice(
        error: value.error!,
        onRetry: () => ref.invalidate(mapStyleProvider(dark)),
      );
    }
    return ClipRRect(
      borderRadius: AppTheme.panelShape,
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: SizedBox(
          height: widget.height,
          child: style == null
              ? const LoadingNotice()
              : Stack(
                  children: [
                    Positioned.fill(
                      child: Semantics(
                        label: widget.label,
                        child: LayoutBuilder(
                          builder: (_, box) => ref.watch(areaMapProvider)(
                            widget.view(style, dark, box.biggest, (zoom) {
                              if (mounted) setState(() => _zoom = zoom);
                            }),
                          ),
                        ),
                      ),
                    ),
                    if (widget.mark case final mark?)
                      Positioned.fill(
                        child: IgnorePointer(child: Center(child: mark)),
                      ),
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 3, 10, 3),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLowest,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          '© OpenStreetMap',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    if (_zoom case final zoom?)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Material(
                          color: colors.surfaceContainerLowest,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppTheme.controlShape,
                            side: BorderSide(color: colors.outlineVariant),
                          ),
                          child: Column(
                            children: [
                              IconButton(
                                onPressed: () => zoom(1),
                                tooltip: 'Acercar',
                                icon: const Icon(Icons.add),
                              ),
                              IconButton(
                                onPressed: () => zoom(-1),
                                tooltip: 'Alejar',
                                icon: const Icon(Icons.remove),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
