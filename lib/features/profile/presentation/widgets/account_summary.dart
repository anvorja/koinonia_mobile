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
        Semantics(
          header: true,
          child: Text('Tu cuenta', style: text.titleLarge),
        ),
        const SizedBox(height: 16),
        if (account.roles.isNotEmpty) ...[
          Text('Tus roles', style: muted),
          Text(
            account.roles.map((role) => role.label).join(', '),
            style: text.bodyLarge,
          ),
          const SizedBox(height: 16),
        ],
        Text('Código de tu cuenta', style: muted),
        Text(account.code, style: text.bodyLarge),
        const SizedBox(height: 4),
        Text(
          'Sirve para que la iglesia te reconozca si alguien más tiene tu '
          'nombre.',
          style: muted,
        ),
      ],
    );
  }
}
