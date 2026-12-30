import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/features/nearby/domain/entities/nearby.dart';

void main() {
  test('the zoom shows the whole distance, and never gets to the doors', () {
    // 1 km to each side in 352 pixels: about 5.7 meters each.
    expect(Closeness.oneKm.zoomFor(400, 3.4), closeTo(13.75, 0.05));
    expect(
      Closeness.oneKm.zoomFor(400, 3.4) - Closeness.twoKm.zoomFor(400, 3.4),
      closeTo(1, 0.001),
    );
    expect(Closeness.steps.zoomFor(400, 3.4), 17);
    expect(Closeness.fiveKm.zoomFor(0, 3.4).isFinite, isTrue);
  });

  test('what the server sends is understood', () {
    final own = OwnNearby.fromJson(const {
      'need': null,
      'home': {'latitude': 3.4, 'longitude': -76},
    });
    expect(own.need, isNull);
    expect(own.home, const Place(3.4, -76));
    expect(
      OwnNearby.fromJson(const {'need': 'FUTURE', 'home': null}).need,
      NearbyNeed.verification,
    );
    final result = Neighbours.fromJson(const {
      'found': [
        {
          'accountId': 'p1',
          'displayName': null,
          'neighborhood': null,
          'point': {'latitude': 3.4, 'longitude': -76.5},
          'closeness': 'HALF_KM',
        },
      ],
      'more': false,
    });
    expect(result.found.single.name, 'Sin nombre');
    expect(result.found.single.closeness, Closeness.halfKm);
  });

  test('around any place, those at that distance come from near to far', () {
    const center = Place(3.45, -76.53);
    Neighbour at(String name, double north, double east) => Neighbour(
      accountId: name,
      name: name,
      point: Place(3.45 + north, -76.53 + east),
    );
    final found = nearTo(
      [at('far', 0, 0.0046), at('second', 0.004, 0), at('first', 0, -0.001)],
      center,
      500,
    );
    expect([for (final each in found) each.name], ['first', 'second']);
    final ring = ringAround(center, 500);
    expect(ring.first, ring.last);
    for (final each in ring) {
      expect(metersBetween(center, each), closeTo(500, 0.5));
    }
  });
}
