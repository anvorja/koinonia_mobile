import '../entities/notice.dart';
import '../entities/notice_choice.dart';

abstract interface class NoticesRepository {
  Future<Inbox> inbox();

  /// Reads those sent until [until], the newest one on the screen.
  Future<void> markRead(DateTime until);

  /// Which subjects reach the phones of this person.
  Future<List<NoticeChoice>> choices();
  Future<void> choose(String topic, {required bool on});
}
