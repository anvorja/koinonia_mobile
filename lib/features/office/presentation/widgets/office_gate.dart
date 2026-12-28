import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/domain/entities/account.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/second_factor_notice.dart';
import '../../domain/repositories/phone_lock.dart';
import '../providers/office_providers.dart';

/// What is behind has data about other people: the role, the code of the
/// authenticator app and the lock of the phone come first.
class OfficeGate extends ConsumerWidget {
  const OfficeGate({
    super.key,
    required this.title,
    required this.allowed,
    required this.builder,
  });

  final String title;

  /// Decided by the server; here it only avoids an error.
  final bool Function(Account account) allowed;
  final Widget Function(Account account) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    final open = ref.watch(officeOpenProvider);
    if (account != null && allowed(account) && open) return builder(account);
    return SubPage(
      title: title,
      children: [
        if (account == null)
          const Text('Ingresa con tu cuenta para continuar.')
        else if (account.secondFactorNeeded)
          const SecondFactorNotice()
        else if (!allowed(account))
          const Text('Tu cuenta no tiene permiso para esta parte.')
        else
          const _Locked(),
      ],
    );
  }
}

class _Locked extends ConsumerStatefulWidget {
  const _Locked();

  @override
  ConsumerState<_Locked> createState() => _LockedState();
}

class _LockedState extends ConsumerState<_Locked> with Attempt {
  Future<void> _open() => attempt(() async {
    final answer = await ref.read(officeOpenProvider.notifier).open();
    if (!mounted) return;
    setState(
      () => _problem = switch (answer) {
        Unlock.done => null,
        Unlock.refused => 'No pudimos confirmar que eres tú. Intenta de nuevo.',
        Unlock.missing =>
          'Este celular no tiene bloqueo. Ponle una huella o una clave en los '
              'ajustes del celular y vuelve.',
      },
    );
  });

  String? _problem;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      const Text(
        'Aquí hay datos de otras personas. Para abrirla, usa tu huella o la '
        'clave con la que desbloqueas este celular.',
      ),
      if (_problem case final problem?) FormError(problem),
      FilledButton.icon(
        onPressed: busy ? null : _open,
        icon: const Icon(Icons.fingerprint, size: 20),
        label: Text(busy ? 'Esperando…' : 'Desbloquear'),
      ),
    ],
  );
}
