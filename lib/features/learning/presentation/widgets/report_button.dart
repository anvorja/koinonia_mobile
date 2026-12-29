import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportButton extends StatelessWidget {
  const ReportButton({super.key, required this.accountId, required this.name});

  final String accountId;
  final String name;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => context.push('/perfil/seguridad/denunciar?de=$accountId'),
    child: Text('Denunciar', semanticsLabel: 'Denunciar a $name'),
  );
}
