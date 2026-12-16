import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'booking_form_page.dart';
import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lab 08: load MAPTILER_KEY from .env (the file is not in Git).
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    debugPrint('.env not found - the map will show "Invalid key".');
  }
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HotelApp());
}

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
      home: const AuthGate(),
    );
  }
}

/// Logged out -> sign-up screen. Logged in -> the booking form.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return BookingFormPage(onSave: FirestoreService().saveBooking);
        }
        return const AuthScreen();
      },
    );
  }
}
