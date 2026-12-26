import 'package:flutter/material.dart';

import '../../../auth/domain/entities/account.dart';

class AccountSummary extends StatelessWidget {
  const AccountSummary({required this.account, super.key});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Con tu código la iglesia te reconoce y tu familia puede agregarte.',
          style: muted,
        ),
        if (account.roles.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Tus roles', style: muted),
          for (final name in account.roleNames)
            Text(name, style: text.bodyLarge),
        ],
      ],
    );
  }
}
