import 'dart:typed_data';

import '../entities/hymnal.dart';

abstract interface class HymnalRepository {
  /// Null when this server has none. Without a connection, the last one read.
  Future<Hymnal?> open();

  /// The image of a page, that stays in this phone.
  Future<Uint8List> page(Hymnal hymnal, int page);

  /// How many pages can be read without a connection.
  Future<int> saved(Hymnal hymnal);
}
