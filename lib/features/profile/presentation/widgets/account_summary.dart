import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/account.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class AccountSummary extends ConsumerWidget {
  const AccountSummary({required this.account, super.key});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final email = ref.watch(ownEmailProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          account.technical
              ? 'Esta cuenta es solo para administrar.'
              : 'Con tu código la iglesia te reconoce y tu familia puede '
                    'agregarte.',
          style: muted,
        ),
        if (email != null) ...[
          const SizedBox(height: 16),
          Text('Correo con el que ingresas', style: muted),
          Text(email, style: text.bodyLarge),
        ],
        const SizedBox(height: 16),
        Text('Tus roles', style: muted),
        if (account.roleNames.isEmpty)
          Text('Ninguno por ahora', style: text.bodyLarge),
        for (final name in account.roleNames) Text(name, style: text.bodyLarge),
      ],
    );
  }
}
