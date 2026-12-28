import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../auth/domain/entities/account.dart';
import 'profile_name_form.dart';

/// Who is signed in. The form opens only to change the name.
class OwnName extends StatefulWidget {
  const OwnName({super.key, required this.account});

  final Account account;

  @override
  State<OwnName> createState() => _OwnNameState();
}

class _OwnNameState extends State<OwnName> {
  bool _editing = false;

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.account.code));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Código copiado')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = widget.account.displayName;
    if (name == null || _editing) {
      return ProfileNameForm(onSaved: () => setState(() => _editing = false));
    }
    return Row(
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 24,
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            child: Text(
              name.characters.first.toUpperCase(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimary,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(name, style: theme.textTheme.titleMedium),
              Text(
                'Código ${widget.account.code}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _copyCode,
          tooltip: 'Copiar tu código',
          icon: const Icon(Icons.copy_outlined, size: 22),
        ),
        IconButton(
          onPressed: () => setState(() => _editing = true),
          tooltip: 'Cambiar tu nombre',
          icon: const Icon(Icons.edit_outlined, size: 22),
        ),
      ],
    );
  }
}
