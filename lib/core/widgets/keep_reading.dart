import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads a provider again every so often while the app is in front, and each
/// time it comes back to it.
void keepReading(Ref ref, Duration often) {
  final again = Timer(often, ref.invalidateSelf);
  final listener = AppLifecycleListener(
    onHide: again.cancel,
    onResume: ref.invalidateSelf,
  );
  ref
    ..onDispose(again.cancel)
    ..onDispose(listener.dispose);
}
