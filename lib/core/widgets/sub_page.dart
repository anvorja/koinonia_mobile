import 'package:flutter/material.dart';

import 'page_body.dart';

/// A page opened from another one, with the way back always visible.
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    this.description,
    this.onRefresh,
    required this.children,
  });

  final String title;
  final String? description;
  final Future<void> Function()? onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    // A transparent bar would make Flutter draw white status icons.
    appBar: AppBar(scrolledUnderElevation: 0),
    body: PageBody(
      title: title,
      description: description,
      onRefresh: onRefresh,
      children: children,
    ),
  );
}
