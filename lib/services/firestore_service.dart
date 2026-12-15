// lib/services/firestore_service.dart
// Collections used (the PDF screenshot needs both): hotels, reservations
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _hotels =>
      _db.collection('hotels');
  CollectionReference<Map<String, dynamic>> get _reservations =>
      _db.collection('reservations');

  /// Saves one booking from the booking form into `reservations`.
  /// Also fills `hotels` the first time (needed for Part B's map).
  Future<void> saveBooking(Map<String, dynamic> booking) async {
    await seedHotels();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _reservations.add({
      ...booking,
      'userId': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Adds sample hotels once. Does nothing if `hotels` already has data.
  /// latitude/longitude are used in Part B (markers + nearest hotel).
  Future<void> seedHotels() async {
    final existing = await _hotels.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final samples = [
      {
        'name': 'Riverside Kuching Hotel',
        'location': 'Kuching Waterfront',
        'pricePerNight': 220.0,
        'latitude': 1.5580,
        'longitude': 110.3470,
      },
      {
        'name': 'Samarahan Campus Inn',
        'location': 'Kota Samarahan',
        'pricePerNight': 110.0,
        'latitude': 1.4600,
        'longitude': 110.4330,
      },
      {
        'name': 'Riverside Kuching Hotel - Samarahan',
        'location': 'Kota Samarahan',
        'pricePerNight': 150.0,
        'latitude': 1.4710,
        'longitude': 110.4260,
      },
      {
        'name': 'Riverside Kuching Hotel - Tabuan',
        'location': 'Tabuan Jaya',
        'pricePerNight': 180.0,
        'latitude': 1.5180,
        'longitude': 110.3750,
      },
    ];
    final batch = _db.batch();
    for (final h in samples) {
      batch.set(_hotels.doc(), h);
    }
    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> hotelsStream() =>
      _hotels.snapshots();
}
