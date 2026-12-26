import 'package:flutter/widgets.dart';

import '../error/app_failure.dart';

/// Something that is sent once at a time and may fail.
mixin Attempt<W extends StatefulWidget> on State<W> {
  bool busy = false;
  String? error;

  /// Whether it worked. After it, this widget may be gone.
  Future<bool> attempt(Future<void> Function() action) async {
    if (busy) return false;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
