import 'package:flutter/material.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../providers/office_providers.dart';
import 'text_action.dart';

/// Takes the access away from an account, or gives it back.
class SuspensionAction extends StatelessWidget {
  const SuspensionAction({
    super.key,
    required this.personId,
    required this.name,
    required this.suspended,
  });

  final String personId;
  final String name;
  final bool suspended;

  Future<void> _suspend(BuildContext context, String reason) async {
    try {
      await changeOffice(context, (office) => office.suspend(personId, reason));
    } on AppFailure catch (failure) {
      // What is wrong with the reason says more than the general message.
      throw AppFailure(
        status: failure.status,
        code: failure.code,
        message: failure.details['reason'] ?? failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) => suspended
      ? ConfirmButton(
          key: const ValueKey('reactivate'),
          label: 'Reactivar cuenta',
          message:
              '$name podrá ingresar de nuevo, con los roles que '
              'conserva.',
          confirmLabel: 'Sí, reactivar',
          onConfirm: () =>
              changeOffice(context, (office) => office.reactivate(personId)),
        )
      : TextAction(
          key: const ValueKey('suspend'),
          removes: true,
          label: 'Suspender cuenta',
          message:
              '$name no podrá usar su cuenta ni sus roles hasta que la '
              'reactiven. El cambio aplica de inmediato.',
          field: 'Motivo',
          help:
              'Solo lo ven quienes pueden suspender cuentas. No escribas '
              'detalles íntimos.',
          maxLength: 300,
          send: 'Suspender',
          onSend: (reason) => _suspend(context, reason),
        );
}
