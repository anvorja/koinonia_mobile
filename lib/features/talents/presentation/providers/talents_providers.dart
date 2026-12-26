import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/talents_repository_impl.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/talent.dart';
import '../../domain/repositories/talents_repository.dart';

final talentsRepositoryProvider = Provider<TalentsRepository>(
  (ref) => TalentsRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: all of them are forgotten when nobody looks, so they never reach
// the next person who signs in on this phone.
final ownTalentsProvider = FutureProvider.autoDispose<OwnTalents>(
  (ref) => ref.watch(talentsRepositoryProvider).own(),
);

final contactsProvider = FutureProvider.autoDispose<List<Contact>>(
  (ref) => ref.watch(talentsRepositoryProvider).contacts(),
);

/// How many wait for an answer. Apart from [contactsProvider], because the home
/// page stays open all the time.
final waitingContactsProvider = FutureProvider.autoDispose<int>((ref) async {
  final contacts = await ref.watch(talentsRepositoryProvider).contacts();
  return contacts.where((each) => each.waitsForMe).length;
});

final personTalentsProvider = FutureProvider.autoDispose
    .family<List<Talent>, String>(
      (ref, accountId) =>
          ref.watch(talentsRepositoryProvider).ofPerson(accountId),
    );

/// One page of a search, and where it starts.
final talentSearchProvider = FutureProvider.autoDispose
    .family<TalentPage, (TalentFilters, String?)>(
      (ref, page) =>
          ref.watch(talentsRepositoryProvider).search(page.$1, page.$2),
    );
