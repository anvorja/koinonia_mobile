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

  void _close() => setState(() => _editing = false);

  /// Whoever goes to another page or tab finds it closed when they return.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inFront =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!inFront) _editing = false;
  }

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
    if (name == null) return ProfileNameForm(onSaved: _close);
    if (_editing) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, _) => _close(),
        child: ProfileNameForm(onSaved: _close, onClose: _close),
      );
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
          color: Theme.of(context).colorScheme.secondary,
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
