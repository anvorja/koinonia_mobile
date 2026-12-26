import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/notices_providers.dart';
import '../providers/push_providers.dart';

/// Joins the notices of the phone with the app while it is open.
class PushLink extends ConsumerStatefulWidget {
  const PushLink({super.key, required this.onOpen, required this.child});

  /// The person tapped a notice.
  final VoidCallback onOpen;
  final Widget child;

  @override
  ConsumerState<PushLink> createState() => _PushLinkState();
}

class _PushLinkState extends ConsumerState<PushLink> {
  final _following = <StreamSubscription<void>>[];

  @override
  void initState() {
    super.initState();
    final push = ref.read(pushRepositoryProvider);
    ref.listenManual(authControllerProvider, (_, auth) {
      if (auth.isLoading || auth.hasError) return;
      // Whoever has no session here receives nothing here.
      unawaited(auth.value == null ? push.turnOff() : push.refresh());
    }, fireImmediately: true);
    _following
      ..add(push.arrivals.listen((_) => ref.invalidate(inboxProvider)))
      ..add(
        push.openings.listen((_) {
          ref.invalidate(inboxProvider);
          widget.onOpen();
        }),
      );
  }

  @override
  void dispose() {
    for (final each in _following) {
      unawaited(each.cancel());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
