import 'package:flutter/material.dart';

/// What was asked and, if there is one, the thanks.
class PrayerText extends StatelessWidget {
  const PrayerText({super.key, required this.text, this.thanks});

  final String text;
  final String? thanks;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text(text),
      if (thanks case final thanks?) Text('Agradecimiento: $thanks'),
    ],
  );
}
