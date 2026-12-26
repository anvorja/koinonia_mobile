import '../entities/notice.dart';

abstract interface class NoticesRepository {
  Future<Inbox> inbox();

  /// Reads those sent until [until], the newest one on the screen.
  Future<void> markRead(DateTime until);
}
