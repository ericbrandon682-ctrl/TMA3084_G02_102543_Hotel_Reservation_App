import 'package:flutter/material.dart';

import 'booking_form_page.dart';

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riverside Kuching Hotel',
      debugShowCheckedModeBanner: false,
      // VISUAL CHANGE 1: navy and gold colour scheme instead of the teal default.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F4E79),
          tertiary: const Color(0xFFC08A2E),
        ),
      ),
      home: const BookingFormPage(),
    );
  }
}
