// lib/screens/hotel_map_screen.dart
// Lab 08 Part B: MapTiler + free_map (Lesson 10, slides 37-48).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';

import '../hotel_locations.dart';

/// The MapTiler key comes from .env (never from the code or Git).
String get mapTilerKey =>
    dotenv.isInitialized ? (dotenv.env['MAPTILER_KEY'] ?? '') : '';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({super.key, this.hotels});

  /// Hotels to show. Null = read the Firestore `hotels` collection.
  /// Tests can pass their own list here.
  final Stream<List<HotelPin>>? hotels;

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  static const _fcsit = LatLng(fcsitLat, fcsitLng);

  late final MapController _map;
  late final Stream<List<HotelPin>> _hotels;
  List<HotelPin> _latestHotels = const [];
  LatLng? _me;
  String? _permissionMessage;
  bool _showSettingsButton = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _map = MapController();
    _hotels = widget.hotels ??
        FirebaseFirestore.instance.collection('hotels').snapshots().map(
              (snap) => snap.docs
                  .map((d) => HotelPin.fromMap(d.id, d.data()))
                  .toList(),
            );
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  // ---------- Locate me, then the nearest hotel ----------
  Future<void> _locateMe() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showPermissionMessage(
          'Location is turned off. Turn on location in your phone '
          'settings, then tap Locate me again.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        _showPermissionMessage(
          'Location permission was denied, so we cannot find the hotel '
          'nearest to you. You can still browse all hotels on the map. '
          'Tap Locate me to ask again.',
        );
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        _showPermissionMessage(
          'Location permission is blocked for this app. Open the app '
          'settings and allow Location to use Locate me.',
          showSettings: true,
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final me = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _me = me;
        _permissionMessage = null;
      });
      _map.move(me, 14);

      final nearest = nearestHotel(pos.latitude, pos.longitude, _latestHotels);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
          content: Text(nearest?.message ?? 'No hotels loaded yet.'),
          action: nearest == null
              ? null
              : SnackBarAction(
                  label: 'Show',
                  onPressed: () => _map.move(
                    LatLng(nearest.hotel.latitude, nearest.hotel.longitude),
                    16,
                  ),
                ),
        ),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showPermissionMessage(String message, {bool showSettings = false}) {
    if (!mounted) return;
    setState(() {
      _permissionMessage = message;
      _showSettingsButton = showSettings;
    });
  }

  void _zoomBy(double delta) =>
      _map.move(_map.camera.center, _map.camera.zoom + delta);

  void _showHotel(HotelPin h) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            '${h.name} - ${h.location}\n'
            'RM ${h.pricePerNight.toStringAsFixed(0)} per night',
          ),
        ),
      );
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotels near FCSIT'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: StreamBuilder<List<HotelPin>>(
        stream: _hotels,
        builder: (context, snapshot) {
          _latestHotels = snapshot.data ?? _latestHotels;
          final me = _me;

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: _fcsit,
                  initialZoom: 12.5,
                  minZoom: 5,
                  maxZoom: 19,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                        '?key=$mapTilerKey',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(
                    rotate: true,
                    markers: [
                      // FCSIT itself
                      Marker(
                        point: _fcsit,
                        width: 44,
                        height: 44,
                        child: Tooltip(
                          message: 'FCSIT, UNIMAS',
                          child: Icon(Icons.school,
                              color: scheme.primary, size: 36),
                        ),
                      ),
                      // Hotels from Firestore
                      for (final h in _latestHotels)
                        Marker(
                          key: ValueKey('hotel-${h.id}'),
                          point: LatLng(h.latitude, h.longitude),
                          width: 44,
                          height: 44,
                          child: Tooltip(
                            message: h.name,
                            child: GestureDetector(
                              onTap: () => _showHotel(h),
                              child: Icon(Icons.location_pin,
                                  color: scheme.tertiary, size: 40),
                            ),
                          ),
                        ),
                      // The user, after Locate me
                      if (me != null)
                        Marker(
                          point: me,
                          width: 28,
                          height: 28,
                          child: const Tooltip(
                            message: 'You are here',
                            child: Icon(Icons.my_location,
                                color: Colors.blue, size: 26),
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              // Permission denied / location off message
              if (_permissionMessage != null)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Card(
                    key: const Key('permissionMessage'),
                    color: scheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.location_off,
                                  color: scheme.onErrorContainer),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _permissionMessage!,
                                  style: TextStyle(
                                      color: scheme.onErrorContainer),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Close message',
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(
                                    () => _permissionMessage = null),
                              ),
                            ],
                          ),
                          if (_showSettingsButton)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: Geolocator.openAppSettings,
                                child: const Text('Open settings'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Map buttons, each with a tooltip
              Positioned(
                right: 12,
                bottom: 24,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'zoomIn',
                      tooltip: 'Zoom in',
                      onPressed: () => _zoomBy(1),
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'zoomOut',
                      tooltip: 'Zoom out',
                      onPressed: () => _zoomBy(-1),
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: 'fcsit',
                      tooltip: 'Back to FCSIT',
                      onPressed: () => _map.move(_fcsit, 15),
                      child: const Icon(Icons.school),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.extended(
                      key: const Key('locateMe'),
                      heroTag: 'locateMe',
                      tooltip: 'Find my location and the nearest hotel',
                      onPressed: _locating ? null : _locateMe,
                      backgroundColor: scheme.tertiary,
                      foregroundColor: scheme.onTertiary,
                      icon: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location),
                      label: const Text('Locate me'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
