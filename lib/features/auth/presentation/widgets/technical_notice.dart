import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/page_body.dart';

/// The server closes the community to this account; here it says why.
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
              'Esta cuenta es solo para administrar',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'No aparece ni participa en la comunidad, y no te pide dónde '
              'vives. Para participar, ingresa con tu cuenta personal.',
            ),
          ],
        ),
      ),
    ],
  );
}
