import '../entities/nearby.dart';

abstract interface class NearbyRepository {
  Future<OwnNearby> own();

  Future<void> markHome(Place home);

  Future<void> forgetHome();

  Future<Neighbours> search(Closeness within);

  /// Everyone who chose to appear, for who watches over the community.
  Future<Neighbours> everyone();

  /// How the map is drawn, ready for the library that draws it.
  Future<String> mapStyle({required bool dark});
}
