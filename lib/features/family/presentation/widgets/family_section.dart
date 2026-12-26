import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';

/// A part of the page with its list and one thing to add at the end.
class FamilySection extends StatefulWidget {
  const FamilySection({
    super.key,
    required this.title,
    required this.text,
    required this.addLabel,
    required this.form,
    required this.children,
  });

  final String title;
  final String text;

  /// Null when this person cannot add anything.
  final String? addLabel;
  final Widget Function(VoidCallback close) form;
  final List<Widget> children;

  @override
  State<FamilySection> createState() => _FamilySectionState();
}

class _FamilySectionState extends State<FamilySection>
    with AutomaticKeepAliveClientMixin {
  bool _adding = false;

  @override
  bool get wantKeepAlive => _adding;

  void _show(bool adding) {
    if (!mounted) return;
    setState(() => _adding = adding);
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(widget.title),
          Text(widget.text),
          const SizedBox(height: 16),
          ...widget.children,
          if (_adding)
            widget.form(() => _show(false))
          else if (widget.addLabel case final label?)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () => _show(true),
                child: Text(label),
              ),
            ),
        ],
      ),
    );
  }
}

/// A list inside a section.
class FamilyPanel extends StatelessWidget {
  const FamilyPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => children.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Panel(children: children),
        );
}
