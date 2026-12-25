import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/welcome_repository_impl.dart';
import '../../domain/entities/welcome_content.dart';
import '../../domain/repositories/welcome_repository.dart';

final welcomeRepositoryProvider = Provider<WelcomeRepository>(
  (ref) => WelcomeRepositoryImpl(ref.watch(apiClientProvider)),
);

final welcomeContentsProvider = FutureProvider<List<WelcomeContent>>(
  (ref) => ref.watch(welcomeRepositoryProvider).contents(),
);
