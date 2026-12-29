import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'labeled_field.dart';

/// Opens another application, such as WhatsApp or the phone.
class OutsideButton extends StatefulWidget {
  const OutsideButton({
    super.key,
    required this.label,
    required this.link,
    this.failure = 'No pudimos abrir WhatsApp.',
  });

  final String label;
  final String link;
  final String failure;

  @override
  State<OutsideButton> createState() => _OutsideButtonState();
}

class _OutsideButtonState extends State<OutsideButton> {
  bool _failed = false;

  Future<void> _open() async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(widget.link),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      // Said below.
    }
    if (mounted) setState(() => _failed = !opened);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      OutlinedButton(onPressed: _open, child: Text(widget.label)),
      if (_failed) FormError(widget.failure),
    ],
  );
}
