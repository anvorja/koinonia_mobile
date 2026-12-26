import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/page_body.dart';

class PrivacyLinks extends StatelessWidget {
  const PrivacyLinks({super.key});

  static const _links = [
    ('Tus datos', 'Lo que la iglesia tiene de ti', '/perfil/datos'),
    ('Tus talentos', 'Lo que sabes hacer', '/perfil/talentos'),
    ('Familia y hogar', 'Con quién vives y a quién cuidas', '/perfil/familia'),
    ('Visitas', 'Que la iglesia vaya a tu casa', '/perfil/visitas'),
    ('Privacidad', 'Decide quién ve lo tuyo', '/perfil/privacidad'),
    ('Seguridad', 'Denunciar o bloquear a alguien', '/perfil/seguridad'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tus datos y tu privacidad',
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          children: [
            for (final (title, text, path) in _links)
              ListTile(
                title: Text(title, style: theme.textTheme.titleMedium),
                subtitle: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                contentPadding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
                onTap: () => context.push(path),
              ),
          ],
        ),
      ],
    );
  }
}
