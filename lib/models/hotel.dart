// lib/models/hotel.dart
// If your Lab 06 app already has a Hotel class, add the fromFirestore /
// toMap methods and the latitude/longitude fields to it instead.
import 'package:cloud_firestore/cloud_firestore.dart';

class Hotel {
  final String id;
  final String name;
  final String location;
  final double pricePerNight;
  final double rating;
  final double latitude; // needed for Part B (map markers)
  final double longitude; // needed for Part B (map markers)

  Hotel({
    required this.id,
    required this.name,
    required this.location,
    required this.pricePerNight,
    required this.rating,
    required this.latitude,
    required this.longitude,
  });

  factory Hotel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Hotel(
      id: doc.id,
      name: d['name'] ?? '',
      location: d['location'] ?? '',
      pricePerNight: (d['pricePerNight'] ?? 0).toDouble(),
      rating: (d['rating'] ?? 0).toDouble(),
      latitude: (d['latitude'] ?? 0).toDouble(),
      longitude: (d['longitude'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'location': location,
        'pricePerNight': pricePerNight,
        'rating': rating,
        'latitude': latitude,
        'longitude': longitude,
      };
}
