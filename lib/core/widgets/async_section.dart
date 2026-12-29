import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/app_failure.dart';

/// Loading, error and empty states shared by every list.
class AsyncSection<T> extends StatelessWidget {
  const AsyncSection({
    super.key,
    required this.value,
    required this.empty,
    required this.onRetry,
    required this.builder,
    this.only,
  });

  final AsyncValue<List<T>> value;
  final String empty;
  final VoidCallback onRetry;
  final Widget Function(List<T> items) builder;

  /// Leaves the others out.
  final bool Function(T item)? only;

  @override
  Widget build(BuildContext context) {
    if (value.value case final all?) {
      final items = only == null ? all : [...all.where(only!)];
      return items.isEmpty ? Text(empty) : builder(items);
    }
    if (value.error case final error? when !value.isLoading) {
      return ErrorNotice(error: error, onRetry: onRetry);
    }
    return const LoadingNotice();
  }
}

class LoadingNotice extends StatelessWidget {
  const LoadingNotice({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 32),
    child: Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando')),
  );
}

class ErrorNotice extends StatelessWidget {
  const ErrorNotice({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppFailure.messageOf(error)),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onRetry,
          child: const Text('Intentar de nuevo'),
        ),
      ],
    ),
  );
}
