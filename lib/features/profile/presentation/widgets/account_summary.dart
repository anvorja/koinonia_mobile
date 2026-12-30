import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/account.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';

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
    // Who runs the platform does not take part, so there is nothing to say.
    final own = account.technical ? null : ref.watch(ownDataProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          account.technical
              ? 'Cuidas la comunidad sin participar.'
              : 'Con tu código la iglesia te reconoce y tu familia puede '
                    'agregarte.',
          style: muted,
        ),
        if (email != null) ...[
          const SizedBox(height: 16),
          Text('Correo con el que ingresas', style: muted),
          Text(email, style: text.bodyLarge),
        ],
        if (own != null) ...[
          const SizedBox(height: 16),
          Text('Tu relación con la iglesia', style: muted),
          Text(own.relation, style: text.bodyLarge),
          if (own.official == null)
            Text('La iglesia lo confirma cuando hace tu ficha.', style: muted),
        ],
        if (account.roleNames.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Tus roles', style: muted),
          for (final name in account.roleNames)
            Text(name, style: text.bodyLarge),
        ],
      ],
    );
  }
}
