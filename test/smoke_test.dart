import 'package:dahab_hotels/app.dart';
import 'package:dahab_hotels/models/booking.dart';
import 'package:dahab_hotels/models/catalog_result.dart';
import 'package:dahab_hotels/models/hotel.dart';
import 'package:dahab_hotels/providers/api_providers.dart';
import 'package:dahab_hotels/providers/preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dahab_hotels/router/routes.dart';
import 'package:dahab_hotels/screens/hotel_details_screen.dart';
import 'package:dahab_hotels/widgets/main_shell.dart';
import 'package:dahab_hotels/widgets/photo_gallery.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, Object> signedIn = <String, Object>{
  'user_name': 'Mariam',
  'user_email': 'mariam@example.com',
  'user_phone': '01098228899',
  'has_seen_onboarding': true,
};

final Hotel testHotel = Hotel.fromJson(<String, dynamic>{
  'name': 'Test Camp',
  'description': 'A quiet camp by the sea.',
  'address': 'Lighthouse Rd',
  'phone': '+20 1225745034',
  'price_range': 'Dorm LE50 Double Room LE150',
  'latitude': 28.49295,
  'longitude': 34.515861,
  'images': <String>['assets/images/test_1.jpg', 'assets/images/test_2.jpg'],
  'amenities': <String>['Near the beach', 'Garden'],
  'type': 'Camp',
});

/// Lets the zero-length timers dio leaves behind run, so a test never ends
/// with a pending timer.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> pumpApp(
  WidgetTester tester,
  Map<String, Object> saved, {
  List<Hotel>? hotels,
  bool savedCopy = false,
  Size size = const Size(1200, 3000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (hotels != null)
          catalogProvider.overrideWith(
            (ref) => CatalogResult(
              hotels: hotels,
              isSavedCopy: savedCopy,
              message: savedCopy
                  ? 'No internet connection. Showing the saved copy of the list.'
                  : null,
            ),
          ),
      ],
      child: const DahabApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('a fresh install starts on onboarding', (tester) async {
    await pumpApp(tester, <String, Object>{});
    expect(find.text('Find Your Dream Stay'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('a signed in user goes straight to home', (tester) async {
    await pumpApp(tester, signedIn);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('onboarding leads to the sign up form with validation',
      (tester) async {
    await pumpApp(tester, <String, Object>{});
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await tester.pump();
    expect(find.text('Please write your name'), findsOneWidget);
    expect(find.text('Please write your email'), findsOneWidget);
    expect(find.text('Please write your phone number'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('a card opens the details screen through the router',
      (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    expect(find.text('Test Camp'), findsWidgets);

    await tester.tap(find.text('Test Camp').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Services and features'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.byType(PhotoGallery), findsOneWidget);

    await tester.tap(find.byType(PageView));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the heart saves a favourite and the favourites tab shows it',
      (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favorite_hotels'), <String>['Test Camp']);

    await tester.tap(find.text('Favourites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your favourites'), findsOneWidget);
    expect(find.text('Test Camp'), findsWidgets);
    await settle(tester);
  });

  testWidgets('the map tab builds the map with photo pins', (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    await tester.tap(find.text('Map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('1 hotels on the map'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the profile tab logs out and the guard returns to login',
      (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mariam'), findsWidgets);

    await tester.tap(find.text('Log out'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Create your account'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('a small phone shows home and details without overflow',
      (tester) async {
    await pumpApp(
      tester,
      signedIn,
      hotels: <Hotel>[testHotel],
      size: const Size(320, 640),
    );
    expect(find.text('Home'), findsOneWidget);

    // Opened through the real router, so the test does not depend on where a
    // card happens to sit in a short viewport.
    GoRouter.of(
      tester.element(find.byType(MainShell)),
    ).pushNamed(AppRoutes.detailsName, extra: testHotel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HotelDetailsScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HotelDetailsScreen), findsNothing);

    await tester.tap(find.text('Map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FlutterMap), findsOneWidget);

    await tester.tap(find.text('Favourites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Log out'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('landscape home and details do not overflow', (tester) async {
    await pumpApp(
      tester,
      signedIn,
      hotels: <Hotel>[testHotel],
      size: const Size(800, 400),
    );
    expect(find.text('Home'), findsOneWidget);

    // Opened through the real router, so the test does not depend on where a
    // card happens to sit in a short viewport.
    GoRouter.of(
      tester.element(find.byType(MainShell)),
    ).pushNamed(AppRoutes.detailsName, extra: testHotel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HotelDetailsScreen), findsOneWidget);
    await settle(tester);
  });

  testWidgets('home and map show the saved-copy banner when the list is a copy',
      (tester) async {
    await pumpApp(
      tester,
      signedIn,
      hotels: <Hotel>[testHotel],
      savedCopy: true,
    );

    expect(find.textContaining('saved copy of the list'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('saved copy of the list'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the booking form shows its validation messages', (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    await tester.tap(find.text('Test Camp').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Book this place'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Book your stay'), findsOneWidget);

    await tester.tap(find.text('Save booking'));
    await tester.pump();
    expect(find.text('Please choose your arrival date'), findsOneWidget);
    expect(find.text('Please write your phone number'), findsOneWidget);

    // A bad number of nights and guests is refused too.
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.enterText(find.byType(TextFormField).at(2), '20');
    await tester.tap(find.text('Save booking'));
    await tester.pump();
    expect(find.text('At least one night'), findsOneWidget);
    expect(find.text('From 1 to 10 guests'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('a saved booking shows in My bookings and can be cancelled',
      (tester) async {
    final booking = Booking(
      id: '1',
      hotelName: 'Test Camp',
      arrival: DateTime(2026, 12, 20),
      nights: 3,
      guests: 2,
      phone: '01098228899',
    );
    await pumpApp(
      tester,
      <String, Object>{
        ...signedIn,
        'bookings': <String>[booking.toStorage()],
      },
      hotels: <Hotel>[testHotel],
    );

    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('My bookings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Test Camp'), findsOneWidget);
    expect(find.textContaining('20/12/2026'), findsOneWidget);
    expect(find.textContaining('2 guests'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('No bookings yet'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('bookings'), isEmpty);
    await settle(tester);
  });

  testWidgets('the assistant answers a question from the home card',
      (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);

    await tester.tap(find.text('Ask for a place'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(
        find.byType(TextField).last, 'مكان رخيص قريب من البحر');
    await tester.tap(find.text('دوّري'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('فهمت:'), findsOneWidget);
    expect(find.text('Test Camp'), findsWidgets);
    await settle(tester);
  });

  testWidgets('booking and assistant fit a small phone', (tester) async {
    await pumpApp(
      tester,
      signedIn,
      hotels: <Hotel>[testHotel],
      size: const Size(320, 640),
    );
    final router = GoRouter.of(tester.element(find.byType(MainShell)));

    router.pushNamed(AppRoutes.bookingName, extra: testHotel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Book your stay'), findsOneWidget);
    await tester.tap(find.text('Save booking'));
    await tester.pump();
    expect(find.text('Please choose your arrival date'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    router.pushNamed(AppRoutes.assistantName);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('اسألي عن مكان'), findsOneWidget);

    await tester.enterText(
        find.byType(TextField).last, 'مكان رخيص قريب من البحر');
    await tester.tap(find.text('دوّري'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('فهمت:'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the details page opens with the photo gallery and the viewer',
      (tester) async {
    await pumpApp(tester, signedIn, hotels: <Hotel>[testHotel]);
    GoRouter.of(
      tester.element(find.byType(MainShell)),
    ).pushNamed(AppRoutes.detailsName, extra: testHotel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PhotoGallery), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNWidgets(2));

    // Swipe to the second photo: the counter and the dots follow.
    await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    // Tapping a photo opens the full screen viewer.
    await tester.tap(find.byType(PageView));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('a place with one photo shows no counter and no dots',
      (tester) async {
    final singlePhoto = Hotel.fromJson(<String, dynamic>{
      'name': 'One Photo Camp',
      'images': <String>['assets/images/only.jpg'],
      'type': 'Camp',
    });
    await pumpApp(tester, signedIn, hotels: <Hotel>[singlePhoto]);
    GoRouter.of(
      tester.element(find.byType(MainShell)),
    ).pushNamed(AppRoutes.detailsName, extra: singlePhoto);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PhotoGallery), findsOneWidget);
    expect(find.textContaining(' / '), findsNothing);
    expect(find.byType(AnimatedContainer), findsNothing);

    await tester.tap(find.byType(PageView));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
    await settle(tester);
  });
}
