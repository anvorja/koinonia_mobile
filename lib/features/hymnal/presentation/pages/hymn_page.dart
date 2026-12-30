import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/hymnal.dart';
import '../providers/hymnal_providers.dart';

class HymnPage extends ConsumerWidget {
  const HymnPage({super.key, required this.page});

  final int page;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(hymnalProvider)) {
        AsyncData(value: final hymnal?) => _Reader(
          hymnal: hymnal,
          first: page.clamp(1, hymnal.pages),
        ),
        AsyncData() => const PageBody(
          title: 'Himnario',
          children: [Text('El himnario todavía no está publicado.')],
        ),
        AsyncValue(:final error?, isLoading: false) => PageBody(
          title: 'Himnario',
          children: [
            ErrorNotice(
              error: error,
              onRetry: () => ref.invalidate(hymnalProvider),
            ),
          ],
        ),
        _ => const PageBody(title: 'Himnario', children: [LoadingNotice()]),
      };
}

class _Reader extends StatefulWidget {
  const _Reader({required this.hymnal, required this.first});

  final Hymnal hymnal;
  final int first;

  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  late final _pages = PageController(initialPage: widget.first - 1);
  late int _page = widget.first;

  /// While a page is enlarged, moving it does not turn it.
  bool _enlarged = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int by) => _pages.animateToPage(
    _page - 1 + by,
    duration: MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    widget.hymnal.titleOf(_page),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Página anterior',
                onPressed: _page == 1 ? null : () => _turn(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: 'Página siguiente',
                onPressed: _page == widget.hymnal.pages ? null : () => _turn(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pages,
            physics: _enlarged ? const NeverScrollableScrollPhysics() : null,
            allowImplicitScrolling: true,
            itemCount: widget.hymnal.pages,
            onPageChanged: (at) => setState(() {
              _page = at + 1;
              _enlarged = false;
            }),
            itemBuilder: (_, at) => _Sheet(
              page: at + 1,
              title: widget.hymnal.titleOf(at + 1),
              onEnlarge: (enlarged) {
                if (enlarged != _enlarged) setState(() => _enlarged = enlarged);
              },
            ),
          ),
        ),
      ],
    ),
  );
}

/// Always on white: it is a printed score.
class _Sheet extends ConsumerStatefulWidget {
  const _Sheet({
    required this.page,
    required this.title,
    required this.onEnlarge,
  });

  final int page;
  final String title;
  final ValueChanged<bool> onEnlarge;

  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  static const _double = 2.2;
  static const _enough = 1.02;

  final _zoom = TransformationController();
  Offset _touched = Offset.zero;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(
      () => widget.onEnlarge(_zoom.value.getMaxScaleOnAxis() > _enough),
    );
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _toggle() {
    final at = _touched;
    _zoom.value = _zoom.value.getMaxScaleOnAxis() > _enough
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(
              at.dx * (1 - _double),
              at.dy * (1 - _double),
              0,
              1,
            )
            ..scaleByDouble(_double, _double, 1, 1));
  }

  @override
  Widget build(BuildContext context) =>
      switch (ref.watch(hymnalPageProvider(widget.page))) {
        AsyncValue(value: final image?) => GestureDetector(
          onDoubleTapDown: (tap) => _touched = tap.localPosition,
          onDoubleTap: _toggle,
          child: ColoredBox(
            color: Colors.white,
            child: InteractiveViewer(
              transformationController: _zoom,
              maxScale: 5,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: SizedBox.expand(
                  child: Image.memory(
                    image,
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.medium,
                    semanticLabel: 'Partitura y letra: ${widget.title}',
                  ),
                ),
              ),
            ),
          ),
        ),
        AsyncValue(:final error?, isLoading: false) => Padding(
          padding: const EdgeInsets.all(20),
          child: ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(hymnalPageProvider(widget.page)),
          ),
        ),
        _ => const LoadingNotice(),
      };
}
