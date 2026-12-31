import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/page_body.dart';

/// The server lets this account look and correct, never take part.
class TechnicalNotice extends StatelessWidget {
  const TechnicalNotice({super.key});

  @override
  Widget build(BuildContext context) => Panel(
    children: [
      Padding(
        padding: AppTheme.blockPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              'Cuidas la comunidad sin participar',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'Ves todo lo que ve la comunidad y quitas lo que no debería '
              'estar. No apareces ante los demás ni te pide dónde vives. Para '
              'participar, ingresa con tu cuenta personal.',
            ),
          ],
        ),
      ),
    ],
  );
}
