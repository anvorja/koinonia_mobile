import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/notices_providers.dart';

class NoticeBell extends ConsumerWidget {
  const NoticeBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(inboxProvider).value?.unread ?? 0;
    return IconButton(
      tooltip: unread == 0 ? 'Avisos' : 'Avisos, $unread sin leer',
      onPressed: () => context.go('/inicio/avisos'),
      icon: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: AppTheme.gold,
        textColor: AppTheme.ink,
        label: ExcludeSemantics(child: Text(unread > 9 ? '9+' : '$unread')),
        child: const Icon(Icons.notifications_outlined, size: 24),
      ),
    );
  }
}
