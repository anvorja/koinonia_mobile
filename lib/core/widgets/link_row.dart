import 'package:flutter/material.dart';

/// A row that opens another page: icon, name and what is there.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.text,
  });

  final IconData icon;
  final String title;
  final String? text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    return ListTile(
      leading: Icon(icon, size: 22, color: theme.colorScheme.onSurface),
      minLeadingWidth: 22,
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: switch (text) {
        null => null,
        final text => Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(color: quiet),
        ),
      },
      trailing: Icon(Icons.chevron_right, size: 22, color: quiet),
      contentPadding: const EdgeInsets.fromLTRB(16, 2, 12, 2),
      onTap: onTap,
    );
  }
}
