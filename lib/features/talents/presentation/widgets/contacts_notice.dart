import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/talents_providers.dart';

/// On the home page, only while someone waits for an answer.
class ContactsNotice extends ConsumerWidget {
  const ContactsNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(waitingContactsProvider).value ?? 0;
    if (waiting == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            waiting == 1
                ? 'Una persona quiere hablar contigo'
                : '$waiting personas quieren hablar contigo',
            style: theme.textTheme.titleLarge,
          ),
          FilledButton(
            onPressed: () => context.go('/talentos/contactos'),
            child: const Text('Ver y responder'),
          ),
        ],
      ),
    );
  }
}
