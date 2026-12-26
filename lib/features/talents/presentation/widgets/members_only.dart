import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

/// This tab stays open in the background: without the account, or without
/// permission, what it showed goes away. The server decides on its own.
class MembersOnly extends ConsumerWidget {
  const MembersOnly({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(authControllerProvider).value?.communityAccess == true
      ? child
      : const PageBody(
          title: 'Talentos',
          children: [
            Text('Esto se abre cuando la iglesia verifica tu cuenta.'),
          ],
        );
}
