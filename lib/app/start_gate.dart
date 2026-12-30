import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// The first thing on the screen, while the phone hands over what it keeps.
///
/// On a fast iPhone the app may ask before the phone is ready to answer: it
/// asks again, and it never leaves a blank page.
class StartGate extends StatefulWidget {
  const StartGate({
    super.key,
    required this.prepare,
    this.patience = const Duration(seconds: 3),
    this.pause = const Duration(milliseconds: 250),
    this.attempts = 20,
  });

  final Future<Widget> Function() prepare;

  /// For each attempt.
  final Duration patience;
  final Duration pause;
  final int attempts;

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  Widget? _app;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    for (var attempt = 1; attempt <= widget.attempts; attempt++) {
      try {
        final app = await widget.prepare().timeout(widget.patience);
        if (mounted) setState(() => _app = app);
        return;
      } on Object catch (error) {
        debugPrint('Start, attempt $attempt: $error');
        await Future<void>.delayed(widget.pause);
        if (!mounted) return;
      }
    }
    setState(() => _failed = true);
  }

  void _again() {
    setState(() => _failed = false);
    _open();
  }

  @override
  Widget build(BuildContext context) =>
      _app ??
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: Scaffold(
          body: Center(
            child: _failed
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No pudimos abrir Koinonía. Inténtalo de nuevo.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _again,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  )
                // Nearly always it opens before this is seen.
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(seconds: 1),
                    curve: const Interval(0.5, 1),
                    builder: (_, shown, child) =>
                        Opacity(opacity: shown, child: child),
                    child: const CircularProgressIndicator(
                      semanticsLabel: 'Abriendo Koinonía',
                    ),
                  ),
          ),
        ),
      );
}
