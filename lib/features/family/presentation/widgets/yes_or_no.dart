import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';

/// Something another person asked, waiting for an answer.
class YesOrNo extends StatefulWidget {
  const YesOrNo({
    super.key,
    required this.yes,
    required this.about,
    required this.onAnswer,
  });

  final String yes;

  /// Who or what it is about, for those who do not see the screen.
  final String about;
  final Future<void> Function(bool accepted) onAnswer;

  @override
  State<YesOrNo> createState() => _YesOrNoState();
}

class _YesOrNoState extends State<YesOrNo> with Attempt {
  void _send(bool accepted) => attempt(() => widget.onAnswer(accepted));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton(
            onPressed: busy ? null : () => _send(true),
            child: Text(
              widget.yes,
              semanticsLabel: '${widget.yes}: ${widget.about}',
            ),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => _send(false),
            child: Text(
              'No aceptar',
              semanticsLabel: 'No aceptar: ${widget.about}',
            ),
          ),
        ],
      ),
      if (error case final error?) FormError(error),
    ],
  );
}
