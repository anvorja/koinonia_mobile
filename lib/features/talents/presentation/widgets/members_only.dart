import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/technical_notice.dart';

/// This tab stays open in the background: without the account, or without
/// permission, what it showed goes away. The server decides on its own.
class MembersOnly extends ConsumerWidget {
  const MembersOnly({super.key, required this.child, this.watched = false});

  final Widget child;

  /// Whether who runs the platform may look at it.
  final bool watched;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    if (account?.communityAccess == true) return child;
    if (watched && ref.watch(watchingProvider)) return child;
    return PageBody(
      title: 'Comunidad',
      children: [
        if (account?.technical ?? false)
          const TechnicalNotice()
        else
          const Text('Esto se abre cuando la iglesia verifica tu cuenta.'),
      ],
    );
  }
}
