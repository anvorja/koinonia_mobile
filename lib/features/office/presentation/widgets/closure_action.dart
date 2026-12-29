import 'package:flutter/material.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/office_person.dart';
import '../providers/office_providers.dart';
import 'text_action.dart';

/// Deletes an account, or undoes it while there is time.
class ClosureAction extends StatefulWidget {
  const ClosureAction({super.key, required this.person});

  final OfficePerson person;

  @override
  State<ClosureAction> createState() => _ClosureActionState();
}

class _ClosureActionState extends State<ClosureAction> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _close(String reason) async {
    final person = widget.person;
    final code = _code.text.trim().toUpperCase();
    if (reason.isEmpty) {
      throw const AppFailure(
        status: 422,
        code: 'INVALID_REASON',
        message: 'Escribe el motivo.',
      );
    }
    if (code != person.code) {
      throw const AppFailure(
        status: 422,
        code: 'WRONG_CODE',
        message: 'Ese no es el código de esta persona.',
      );
    }
    await changeOffice(
      context,
      (office) => office.closeAccount(person.id, reason, code),
    );
    if (mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    if (person.closed) {
      return ConfirmButton(
        key: const ValueKey('reopen'),
        label: 'Deshacer el borrado',
        message:
            '${person.name} podrá ingresar de nuevo, con los roles y los datos '
            'que tenía.',
        confirmLabel: 'Sí, deshacer',
        onConfirm: () =>
            changeOffice(context, (office) => office.reopenAccount(person.id)),
      );
    }
    return TextAction(
      key: const ValueKey('close'),
      removes: true,
      label: 'Borrar cuenta',
      message:
          '${person.name} pierde el acceso de inmediato. Tienes 30 días para '
          'deshacerlo. Después se borran para siempre su cuenta y lo que '
          'guardó. La ficha oficial de la iglesia se conserva.',
      before: LabeledField(
        label: 'Para confirmar, escribe el código ${person.code}',
        controller: _code,
        maxLength: 20,
        autocorrect: false,
        capitalization: TextCapitalization.characters,
      ),
      field: 'Motivo',
      help:
          'Solo lo ven quienes pueden suspender cuentas. No escribas detalles '
          'íntimos.',
      maxLength: 300,
      send: 'Borrar para siempre',
      onSend: _close,
    );
  }
}
