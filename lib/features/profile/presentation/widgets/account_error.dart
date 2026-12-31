import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

/// Why the account could not be read. Who deleted their own may undo it.
class AccountError extends ConsumerWidget {
  const AccountError(this.error, {super.key});

  static const _closedByOwner = 'ACCOUNT_CLOSED_BY_OWNER';

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (error) {
    AppFailure(code: _closedByOwner, :final message) => _Recover(message),
    _ => ErrorNotice(
      error: error,
      onRetry: () => ref.invalidate(authControllerProvider),
    ),
  };
}

class _Recover extends ConsumerStatefulWidget {
  const _Recover(this.message);

  final String message;

  @override
  ConsumerState<_Recover> createState() => _RecoverState();
}

class _RecoverState extends ConsumerState<_Recover> with Attempt {
  Future<void> _recover() async {
    final changes = ref.read(sessionChangesProvider.notifier);
    if (await attempt(ref.read(profileRepositoryProvider).recoverAccount)) {
      changes.notify();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        child: Text(
          'Tu cuenta se va a borrar',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      Text(widget.message),
      FilledButton(
        onPressed: busy ? null : _recover,
        child: Text(busy ? 'Recuperando…' : 'Recuperar mi cuenta'),
      ),
      if (error case final error?) FormError(error),
    ],
  );
}
