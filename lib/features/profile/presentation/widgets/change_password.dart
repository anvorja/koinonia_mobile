import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/removal_dialog.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class ChangePassword extends ConsumerWidget {
  const ChangePassword({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => LinkRow(
    icon: Icons.password_outlined,
    title: 'Cambiar contraseña',
    text: 'Con un código que te llega por correo',
    onTap: () {
      final auth = ref.read(authControllerProvider.notifier);
      showDialog<bool>(
        context: context,
        builder: (_) => RemovalDialog(
          title: 'Cambiar contraseña',
          message:
              'Se cierran todas tus sesiones, en los navegadores y en la app. '
              'En la página que se abre escribe tu correo y usa el código que '
              'te llega. Después ingresas con la contraseña nueva y, si usas '
              'una app de autenticación, con su código.',
          confirmLabel: 'Cerrar todo y continuar',
          onConfirm: auth.changePassword,
        ),
      );
    },
  );
}
