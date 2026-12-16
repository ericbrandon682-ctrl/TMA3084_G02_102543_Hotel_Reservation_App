// integration_test/app_test.dart
// Lab 08 Part C: runs the REAL app (Firebase, Firestore, map) on the
// emulator and follows a user flow: sign in -> booking page -> hotel map.
//
// Run with:
//   flutter test integration_test/app_test.dart
// If the emulator is signed out, pass a test account:
//   flutter test integration_test/app_test.dart --dart-define=TEST_EMAIL=you@gmail.com --dart-define=TEST_PASSWORD=yourpass
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hotel_reservation_app/main.dart' as app;

const testEmail = String.fromEnvironment('TEST_EMAIL');
const testPassword = String.fromEnvironment('TEST_PASSWORD');

/// Pumps frames for a while. (pumpAndSettle can hang on loading spinners
/// and map tiles, so we wait a fixed time instead.)
Future<void> wait(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('user opens the hotel map from the booking page',
      (tester) async {
    // 1. Launch the real app (Firebase + .env are loaded in main()).
    app.main();
    await wait(tester, 5);

    // 2. Sign in if the app starts on the auth screen.
    if (find.text('Create account').evaluate().isNotEmpty ||
        find.text('Welcome back').evaluate().isNotEmpty) {
      expect(testEmail, isNotEmpty,
          reason: 'Signed out: run with --dart-define=TEST_EMAIL=... '
              'and --dart-define=TEST_PASSWORD=...');
      if (find.text('Create account').evaluate().isNotEmpty) {
        await tester.tap(find.text('Already have an account? Sign in'));
        await wait(tester, 1);
      }
      await tester.enterText(find.byKey(const Key('emailField')), testEmail);
      await tester.enterText(
          find.byKey(const Key('passwordField')), testPassword);
      await tester.tap(find.byKey(const Key('submitButton')));
      await wait(tester, 6);
    }

    // 3. The booking page is shown.
    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Riverside Kuching Hotel'), findsWidgets);

    // 4. Open the map with the map button in the app bar.
    await tester.tap(find.byTooltip('Find hotels on the map'));
    await wait(tester, 5);

    // 5. The map screen shows its title, the Locate me button
    //    and hotel markers loaded from Firestore.
    expect(find.text('Hotels near FCSIT'), findsOneWidget);
    expect(find.text('Locate me'), findsOneWidget);
    expect(find.byTooltip('Back to FCSIT'), findsOneWidget);
    expect(find.byIcon(Icons.location_pin), findsWidgets);

    // 6. Go back to the booking page.
    await tester.pageBack();
    await wait(tester, 2);
    expect(find.text('Book a Room'), findsOneWidget);
  });
}
