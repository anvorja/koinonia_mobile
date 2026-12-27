import '../entities/contact.dart';
import '../entities/talent.dart';

abstract interface class TalentsRepository {
  Future<OwnTalents> own();

  /// With [before] it changes that one; without it, it adds another.
  Future<void> save(TalentDraft draft, {OwnTalent? before});

  Future<void> delete(String id);

  Future<void> askReview(String id);

  /// [after] is where the previous page ended.
  Future<TalentPage> search(TalentFilters filters, String? after);

  Future<List<Talent>> ofPerson(String accountId);

  Future<List<Contact>> contacts();

  Future<void> ask({
    required String talentId,
    required String message,
    required bool sharePhone,
  });

  Future<void> answer(
    String contactId, {
    required bool accepted,
    required String text,
    required bool sharePhone,
  });

  Future<void> end(String contactId);

  /// Null says nothing.
  Future<void> result(String contactId, {required bool? done});
}
