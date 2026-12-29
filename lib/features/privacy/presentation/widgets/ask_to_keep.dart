import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/privacy.dart';
import 'consent_tile.dart';
import 'policy_button.dart';

/// Asks for the permission to keep data where it is needed, without going to
/// another page.
class AskToKeep extends StatelessWidget {
  const AskToKeep({super.key, required this.why, required this.privacy});

  final String why;
  final Privacy privacy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Text(why),
      Panel(
        children: [
          for (final choice in privacy.choices)
            if (choice.purpose == Purpose.personalData)
              ConsentTile(privacy: privacy, choice: choice),
        ],
      ),
      const PolicyButton(),
    ],
  );
}
