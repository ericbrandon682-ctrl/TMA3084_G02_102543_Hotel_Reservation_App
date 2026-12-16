// test/hotel_locations_test.dart
// Unit tests for the Part B "nearest hotel" logic (pure Dart, no device).
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel_locations.dart';

const samarahan = HotelPin(
  id: 'h1',
  name: 'Riverside Kuching Hotel - Samarahan',
  latitude: 1.4710,
  longitude: 110.4260,
);
const campusInn = HotelPin(
  id: 'h2',
  name: 'Samarahan Campus Inn',
  latitude: 1.4600,
  longitude: 110.4330,
);
const waterfront = HotelPin(
  id: 'h3',
  name: 'Riverside Kuching Hotel',
  latitude: 1.5580,
  longitude: 110.3470,
);

void main() {
  group('distanceKm', () {
    test('is zero for the same point', () {
      expect(distanceKm(fcsitLat, fcsitLng, fcsitLat, fcsitLng), 0);
    });

    test('one degree of latitude is about 111 km', () {
      expect(distanceKm(0, 0, 1, 0), closeTo(111.2, 0.5));
    });

    test('gives the same answer in both directions', () {
      final a = distanceKm(fcsitLat, fcsitLng, 1.5580, 110.3470);
      final b = distanceKm(1.5580, 110.3470, fcsitLat, fcsitLng);
      expect(a, closeTo(b, 0.0001));
    });

    test('FCSIT to the Samarahan hotel is under 1 km', () {
      final km = distanceKm(fcsitLat, fcsitLng, samarahan.latitude,
          samarahan.longitude);
      expect(km, greaterThan(0.2));
      expect(km, lessThan(1.0));
    });

    test('FCSIT to Kuching Waterfront is more than 10 km', () {
      final km = distanceKm(fcsitLat, fcsitLng, waterfront.latitude,
          waterfront.longitude);
      expect(km, greaterThan(10));
    });
  });

  group('nearestHotel', () {
    test('returns null when there are no hotels', () {
      expect(nearestHotel(fcsitLat, fcsitLng, []), isNull);
    });

    test('returns the only hotel when there is one', () {
      final n = nearestHotel(fcsitLat, fcsitLng, [waterfront]);
      expect(n!.hotel.id, 'h3');
    });

    test('picks the closest hotel to FCSIT', () {
      final n =
          nearestHotel(fcsitLat, fcsitLng, [waterfront, campusInn, samarahan]);
      expect(n!.hotel.id, 'h1');
    });

    test('picks the Kuching hotel when the user is in Kuching', () {
      final n = nearestHotel(1.5570, 110.3460, [samarahan, waterfront]);
      expect(n!.hotel.name, 'Riverside Kuching Hotel');
    });

    test('the order of the list does not change the answer', () {
      final a = nearestHotel(fcsitLat, fcsitLng, [samarahan, campusInn]);
      final b = nearestHotel(fcsitLat, fcsitLng, [campusInn, samarahan]);
      expect(a!.hotel.id, b!.hotel.id);
    });

    test('stores the distance it found', () {
      final n = nearestHotel(fcsitLat, fcsitLng, [samarahan])!;
      expect(
        n.km,
        closeTo(
          distanceKm(fcsitLat, fcsitLng, samarahan.latitude,
              samarahan.longitude),
          0.0001,
        ),
      );
    });
  });

  group('NearestHotel.message', () {
    test('shows the name and the distance to one decimal place', () {
      const n = NearestHotel(campusInn, 1.234);
      expect(n.message, 'Nearest hotel: Samarahan Campus Inn, 1.2 km away');
    });

    test('rounds the distance', () {
      const n = NearestHotel(campusInn, 0.46);
      expect(n.message, endsWith('0.5 km away'));
    });
  });

  group('HotelPin.fromMap', () {
    test('reads every field from a Firestore document', () {
      final h = HotelPin.fromMap('abc', {
        'name': 'Test Hotel',
        'latitude': 1.5,
        'longitude': 110.4,
        'location': 'Kuching',
        'pricePerNight': 200.0,
      });
      expect(h.id, 'abc');
      expect(h.name, 'Test Hotel');
      expect(h.latitude, 1.5);
      expect(h.longitude, 110.4);
      expect(h.location, 'Kuching');
      expect(h.pricePerNight, 200.0);
    });

    test('accepts whole numbers for coordinates and price', () {
      final h = HotelPin.fromMap('x', {
        'name': 'Int Hotel',
        'latitude': 1,
        'longitude': 110,
        'pricePerNight': 150,
      });
      expect(h.latitude, 1.0);
      expect(h.longitude, 110.0);
      expect(h.pricePerNight, 150.0);
    });

    test('uses safe defaults when fields are missing', () {
      final h = HotelPin.fromMap('empty', {});
      expect(h.name, 'Unnamed hotel');
      expect(h.latitude, 0);
      expect(h.longitude, 0);
      expect(h.location, '');
      expect(h.pricePerNight, 0);
    });
  });

  test('FCSIT coordinates match Lesson 10', () {
    expect(fcsitLat, 1.46829);
    expect(fcsitLng, 110.42905);
  });
}
