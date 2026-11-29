import 'package:flutter/material.dart';

/// The room the guest picks on the booking form.
enum RoomPreference { single, double, family }

/// One room type shown as an expansion panel.
class RoomType {
  RoomType({
    required this.preference,
    required this.name,
    required this.icon,
    required this.description,
    required this.pricePerNight,
    this.isExpanded = false,
  });

  final RoomPreference preference;
  final String name;
  final IconData icon;
  final String description;
  final int pricePerNight;
  bool isExpanded;
}

/// Builds the three rooms. The preferred room starts open.
List<RoomType> buildRooms(RoomPreference preferred) {
  return [
    RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.single_bed,
      description: 'One guest, one single bed. RM 120 per night.',
      pricePerNight: 120,
      isExpanded: preferred == RoomPreference.single,
    ),
    RoomType(
      preference: RoomPreference.double,
      name: 'Double Room',
      icon: Icons.bed,
      description: 'Two guests, one double bed. RM 180 per night.',
      pricePerNight: 180,
      isExpanded: preferred == RoomPreference.double,
    ),
    RoomType(
      preference: RoomPreference.family,
      name: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area. RM 260 per night.',
      pricePerNight: 260,
      isExpanded: preferred == RoomPreference.family,
    ),
  ];
}
