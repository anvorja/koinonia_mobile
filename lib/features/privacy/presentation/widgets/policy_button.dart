import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PolicyButton extends StatelessWidget {
  const PolicyButton({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton(
      onPressed: () => context.push('/perfil/politica'),
      child: const Text('Leer la política de datos'),
    ),
  );
}
