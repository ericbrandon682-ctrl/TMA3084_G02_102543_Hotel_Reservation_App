// test/hotel_map_screen_test.dart
// Widget tests for the Part B map screen. Hotels are passed in directly,
// so the test needs no Firebase and no GPS.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel_locations.dart';
import 'package:hotel_reservation_app/screens/hotel_map_screen.dart';

const testHotels = [
  HotelPin(
    id: 'h1',
    name: 'Samarahan Campus Inn',
    latitude: 1.4650,
    longitude: 110.4300,
    location: 'Kota Samarahan',
    pricePerNight: 110,
  ),
  HotelPin(
    id: 'h2',
    name: 'FCSIT Lodge',
    latitude: 1.4700,
    longitude: 110.4280,
    location: 'Kota Samarahan',
    pricePerNight: 150,
  ),
];

Future<void> openMap(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HotelMapScreen(hotels: Stream.value(testHotels)),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('shows the title', (tester) async {
    await openMap(tester);
    expect(find.text('Hotels near FCSIT'), findsOneWidget);
  });

  testWidgets('shows the FCSIT marker', (tester) async {
    await openMap(tester);
    expect(find.byTooltip('FCSIT, UNIMAS'), findsOneWidget);
  });

  testWidgets('shows a marker for each hotel', (tester) async {
    await openMap(tester);
    expect(find.byTooltip('Samarahan Campus Inn'), findsOneWidget);
    expect(find.byTooltip('FCSIT Lodge'), findsOneWidget);
  });

  testWidgets('every map button has a tooltip', (tester) async {
    await openMap(tester);
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    expect(find.byTooltip('Back to FCSIT'), findsOneWidget);
    expect(find.byTooltip('Find my location and the nearest hotel'),
        findsOneWidget);
  });

  testWidgets('shows the Locate me button', (tester) async {
    await openMap(tester);
    expect(find.text('Locate me'), findsOneWidget);
  });

   testWidgets('each hotel marker uses a pin icon', (tester) async {
    await openMap(tester);
    expect(find.byIcon(Icons.location_pin), findsNWidgets(2));
  });

  testWidgets('zoom and Back to FCSIT buttons work', (tester) async {
    await openMap(tester);
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back to FCSIT'));
    await tester.pump();
    expect(find.text('Hotels near FCSIT'), findsOneWidget);
  });

  testWidgets('no permission message before Locate me is tapped',
      (tester) async {
    await openMap(tester);
    expect(find.byKey(const Key('permissionMessage')), findsNothing);
  });
}
