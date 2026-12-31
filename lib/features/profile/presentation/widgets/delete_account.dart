import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

class DeleteAccount extends StatelessWidget {
  const DeleteAccount({super.key});

  @override
  Widget build(BuildContext context) => Panel(
    children: [
      LinkRow(
        icon: Icons.person_remove_outlined,
        title: 'Borrar mi cuenta',
        text: 'Tienes 30 días para arrepentirte',
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => const _DeleteDialog(),
        ),
      ),
    ],
  );
}

class _DeleteDialog extends ConsumerStatefulWidget {
  const _DeleteDialog();

  @override
  ConsumerState<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends ConsumerState<_DeleteDialog> with Attempt {
  static const _word = 'BORRAR';
  final _written = TextEditingController();

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final changes = ref.read(sessionChangesProvider.notifier);
    final done = await attempt(
      () => ref.read(profileRepositoryProvider).closeAccount(_written.text),
    );
    if (!done) return;
    // What this person could see is not theirs to see any more.
    changes.notify();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      scrollable: true,
      title: const Text('Borrar tu cuenta'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text(
            'Dejas de aparecer y de usar Koinonía en este momento. A los 30 '
            'días se borra para siempre lo que guardaste. Si te arrepientes '
            'antes, ingresa de nuevo y recupérala.',
          ),
          const Text(
            'La iglesia conserva solo lo que explica la política de datos. Si '
            'diriges un grupo o un ministerio, avisa antes a la iglesia.',
          ),
          TextButton(
            onPressed: busy
                ? null
                : () {
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push('/perfil/politica');
                  },
            child: const Text('Leer la política de datos'),
          ),
          LabeledField(
            label: 'Para confirmar, escribe $_word',
            controller: _written,
            capitalization: TextCapitalization.characters,
            autocorrect: false,
          ),
          if (error case final error?) FormError(error),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        ListenableBuilder(
          listenable: _written,
          builder: (context, _) => FilledButton(
            style: AppTheme.removes(context),
            onPressed: busy || _written.text.trim().toUpperCase() != _word
                ? null
                : _delete,
            child: Text(busy ? 'Un momento…' : 'Borrar mi cuenta'),
          ),
        ),
      ],
    ),
  );
}
