import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';

class PrivacyLinks extends StatelessWidget {
  const PrivacyLinks({super.key, this.technical = false});

  /// That account has nothing of its own to show in the community.
  final bool technical;

  static const _links = [
    (
      Icons.badge_outlined,
      'Tus datos',
      'Lo que la iglesia tiene de ti',
      '/perfil/datos',
    ),
    (
      Icons.handshake_outlined,
      'Tus talentos',
      'Lo que sabes hacer',
      '/perfil/talentos',
    ),
    (
      Icons.group_outlined,
      'Familia y hogar',
      'Con quién vives y a quién cuidas',
      '/perfil/familia',
    ),
    (
      Icons.door_front_door_outlined,
      'Visitas',
      'Que la iglesia vaya a tu casa',
      '/perfil/visitas',
    ),
    (
      Icons.home_outlined,
      'Acompañamiento en casa',
      'Compañía o ayuda en tu casa',
      '/perfil/acompanamiento',
    ),
    (
      Icons.visibility_outlined,
      'Privacidad',
      'Decide quién ve lo tuyo',
      '/perfil/privacidad',
    ),
    (
      Icons.shield_outlined,
      'Seguridad',
      'Denunciar o bloquear a alguien',
      '/perfil/seguridad',
    ),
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
            technical ? 'Seguridad de tu cuenta' : 'Tus datos y tu privacidad',
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          children: [
            for (final (icon, title, text, path) in _links)
              if (!technical || path == '/perfil/seguridad')
                LinkRow(
                  icon: icon,
                  title: title,
                  text: text,
                  onTap: () => context.push(path),
                ),
          ],
        ),
      ],
    );
  }
}
