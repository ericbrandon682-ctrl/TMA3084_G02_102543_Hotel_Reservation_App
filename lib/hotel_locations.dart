// lib/hotel_locations.dart
// Pure Dart (no Flutter, no Firebase), so it is easy to unit test in Part C.
import 'dart:math';

/// FCSIT, UNIMAS (from Lesson 10, slide 21).
const double fcsitLat = 1.46829;
const double fcsitLng = 110.42905;

/// One hotel as shown on the map.
class HotelPin {
  const HotelPin({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.location = '',
    this.pricePerNight = 0,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String location;
  final double pricePerNight;

  /// Builds a pin from a Firestore `hotels` document.
  factory HotelPin.fromMap(String id, Map<String, dynamic> data) {
    return HotelPin(
      id: id,
      name: (data['name'] ?? 'Unnamed hotel') as String,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      location: (data['location'] ?? '') as String,
      pricePerNight: (data['pricePerNight'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Straight-line distance in kilometres (haversine formula).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));
}

/// The nearest hotel and how far it is.
class NearestHotel {
  const NearestHotel(this.hotel, this.km);
  final HotelPin hotel;
  final double km;

  /// The message shown after "Locate me".
  String get message =>
      'Nearest hotel: ${hotel.name}, ${km.toStringAsFixed(1)} km away';
}

/// Returns null when the list is empty.
NearestHotel? nearestHotel(double lat, double lng, List<HotelPin> hotels) {
  NearestHotel? best;
  for (final h in hotels) {
    final km = distanceKm(lat, lng, h.latitude, h.longitude);
    if (best == null || km < best.km) best = NearestHotel(h, km);
  }
  return best;
}
