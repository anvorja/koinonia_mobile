import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';

typedef _Place = ({IconData icon, String title, String text, String path});

/// Every section, by what someone comes to do. The same groups as on the web.
class HomeSections extends StatelessWidget {
  const HomeSections({super.key, required this.known, required this.member});

  /// Someone signed in, or perhaps did and there is no connection.
  final bool known;

  /// They see what is of the community.
  final bool member;

  @override
  Widget build(BuildContext context) {
    final groups = <(String, List<_Place>)>[
      (
        'Todos los días',
        [
          if (known)
            (
              icon: Icons.volunteer_activism_outlined,
              title: 'Oración',
              text: 'Pide oración y elige quién la lee',
              path: '/inicio/oracion',
            ),
          if (member)
            (
              icon: Icons.emergency_outlined,
              title: 'Emergencias',
              text: 'Di si estás bien, pide ayuda u ofrécela',
              path: '/inicio/emergencias',
            ),
          if (known)
            (
              icon: Icons.contact_support_outlined,
              title: 'Asistente',
              text: 'Pregunta cómo usar Koinonía o a qué hora hay culto',
              path: '/inicio/asistente',
            ),
        ],
      ),
      (
        'Comunidad',
        [
          if (member)
            (
              icon: Icons.home_outlined,
              title: 'Grupos en hogares',
              text: 'Lee la Biblia y ora en una casa de tu barrio',
              path: '/inicio/grupos',
            ),
          if (member)
            (
              icon: Icons.place_outlined,
              title: 'Cerca de Ti',
              text: 'Quién de la comunidad vive en tu cuadra o en tu barrio',
              path: '/inicio/cerca',
            ),
        ],
      ),
      (
        'Servir y compartir',
        [
          if (member)
            (
              icon: Icons.diversity_1_outlined,
              title: 'Voluntariado',
              text: 'Lo que hace falta en los ministerios',
              path: '/inicio/voluntariado',
            ),
          if (member)
            (
              icon: Icons.directions_car_outlined,
              title: 'Transporte',
              text: 'Pide un cupo para ir a un encuentro',
              path: '/inicio/transporte',
            ),
          if (member)
            (
              icon: Icons.card_giftcard_outlined,
              title: 'Donaciones y préstamos',
              text: 'Da lo que no usas y pide lo que te hace falta',
              path: '/inicio/donaciones',
            ),
          (
            icon: Icons.shopping_basket_outlined,
            title: 'Qué se necesita hoy',
            text: 'Lo que puedes llevar a la iglesia para quien lo necesita',
            path: '/inicio/se-necesita',
          ),
        ],
      ),
      (
        'Aprender y trabajar',
        [
          if (member)
            (
              icon: Icons.school_outlined,
              title: 'Talleres y mentorías',
              text: 'Aprende o enseña lo que sabes, gratis',
              path: '/inicio/talleres',
            ),
          if (member)
            (
              icon: Icons.storefront_outlined,
              title: 'Emprendimientos y empleos',
              text: 'Lo que hace la comunidad y los empleos que conoce',
              path: '/inicio/emprendimientos',
            ),
        ],
      ),
      (
        'Recursos',
        [
          if (known)
            (
              icon: Icons.menu_book_outlined,
              title: 'Himnario',
              text: 'Los himnos de los domingos, por número o título',
              path: '/inicio/himnario',
            ),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, places) in groups)
          if (places.isNotEmpty) ...[
            SectionTitle(title),
            Panel(
              children: [
                for (final each in places)
                  LinkRow(
                    icon: each.icon,
                    title: each.title,
                    text: each.text,
                    onTap: () => context.go(each.path),
                  ),
              ],
            ),
            const SizedBox(height: 28),
          ],
      ],
    );
  }
}
