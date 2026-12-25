import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/declaration_repository_impl.dart';
import '../../domain/entities/declaration.dart';
import '../../domain/repositories/declaration_repository.dart';

final declarationRepositoryProvider = Provider<DeclarationRepository>(
  (ref) => DeclarationRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Forgotten when nobody looks at it, so it never reaches the next person who
/// signs in on this phone.
final ownDeclarationProvider = FutureProvider.autoDispose<SentDeclaration?>(
  (ref) => ref.watch(declarationRepositoryProvider).own(),
);
