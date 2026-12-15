# Dahab Hotels

A guide to the hotels, camps, apartments and dive centres of Dahab, Egypt.
The app shows 35 places with photos, prices, services, phone numbers and a map,
so a visitor can compare where to stay and find the way there.

## The idea

Dahab has three kinds of places to sleep: hotels, camps and apartments, plus a
few dive centres. The app puts them in one list you can search and filter by
type, by area of Dahab, and by "best value" or "most services".
Every place has a details page that opens with a swipeable photo gallery, then
its price, services, contact details and a link to Google Maps. You can save places to your favourites,
see all of them on a map with a photo pin, and get a driving route to any of
them. A small card on the home screen shows the current weather in Dahab.

### Booking a place

Every details page has a "Book this place" button. It opens a form: arrival date
from a date picker, number of nights, number of guests and a phone number, each
with its own validation message. Saving writes the booking to
shared_preferences through the bookings provider, shows a confirmation, and the
booking then appears in Profile -> My bookings, where it can be cancelled.
There is no payment and no server: a booking is a note kept on the phone.

### The question assistant

The card under the weather opens a screen where you type a sentence, in Arabic
or English: "مكان رخيص قريب من البحر", "cheap place with a pool",
"فندق في المشربة". `lib/services/question_assistant.dart` reads it with plain
word lists, never with an API, so it works offline:

1. price: cheap / mid / expensive words, or a number you type ("under 300");
2. area: the same Dahab areas the home screen already uses, with Arabic names;
3. type: hotel, camp, apartments or dive centre;
4. services: pool, wi-fi, breakfast, sea, diving, air conditioning.

A place that fails a filter is dropped. The rest are scored (services and area
weigh most) and the best 8 are shown with a one line reason such as
"رخيص · في المشربة · وفيها مسبح". When nothing matches, the screen shows what it
understood, so you can see why.

### When there is no internet

The app never shows a blank screen or pretends old data is new. The live list is
requested first; if that request fails, the app reads the copy of the list saved
inside it (`assets/dahab_hotels.json`) and a slim bar appears on Home and on the
Map that says the list is the saved copy, why the live copy failed (no
connection, a timeout, a 404 from the server), and offers a "Try again" button
that goes back to the network. The weather card and the map tiles still need a
connection, so they keep their own error state and retry.

## Screenshots


### Onboarding
![Onboarding](<docs/screenshots/localhost_54985_.png>)
The first slide, with Skip in the corner and Next at the bottom.

### Sign up
![Sign up](<docs/screenshots/localhost_63229_.png>)
Name, email and phone, each with its own validation message.

### Home
![Home](<docs/screenshots/localhost_63229_ (1).png>)
The search field, the chips, the type tabs and the Top picks cards.

### Details
![Details](<docs/screenshots/localhost_63229_ (2).png>)
The photo gallery, the price, the services and the contact rows.

### Map
![Map](<docs/screenshots/localhost_63229_ (3).png>)
All 35 places as photo pins, with the route line to one of them.

### Favourites
![Favourites](<docs/screenshots/localhost_63229_ (4).png>)
The places saved with the heart.

### Profile
![Profile](<docs/screenshots/localhost_63229_ (5).png>)
The signed-in person, My bookings and Log out.


## Packages used

| Package | Why it is in the project |
| --- | --- |
| `go_router` | every screen has a named route, the hotel is passed to the details screen, and a `redirect` guard blocks the home screen until the person finished onboarding and signed up |
| `dio` | all network calls in one `ApiService` class, with a saved-copy fallback for the hotels list |
| `flutter_riverpod` | state management: `FutureProvider` for the data, `Notifier` for auth and favourites |
| `shared_preferences` | the signed-in user, the onboarding flag and the favourites survive closing the app |
| `flutter_map` + `latlong2` | the OpenStreetMap map, the photo pins and the route line |
| `url_launcher` | opening phone, email, websites and Google Maps outside the app |
| `geolocator` | the person's own location, used as the start of the route |

## Why Riverpod

The app has two kinds of state, and they are not the same thing:

1. **Data that comes from the internet.** The hotels and the weather arrive
   later, and they can fail. `FutureProvider` gives one value that already
   holds the three cases: loading, error and data. The screen asks for that
   value with `ref.watch`, and it never needs its own `isLoading` flag,
   `try/catch` or `setState`. A retry is one line: `ref.invalidate(provider)`.
2. **Data the person changes.** Signing up, logging out and tapping a heart.
   These are `Notifier`s: a small class with a `build()` method that returns
   the first state, and methods that write the new state and save it to
   `shared_preferences` at the same time.

Riverpod also keeps the logic out of the widgets. `HomeScreen` does not know
how a hotel is downloaded; it only draws what `catalogProvider` gives it.
`ApiService` is created once by `apiServiceProvider`, so a widget can never
build its own network client.

## How state flows

```
SharedPreferences ──► preferencesProvider (given to the app in main())
                          │
        ┌─────────────────┴──────────────────┐
        ▼                                    ▼
 authProvider (Notifier)              favoritesProvider (Notifier)
   name, email, phone,                  Set<String> of hotel names
   hasOnboarded                              │
        │                                    │
        ▼                                    ▼
 routerProvider ── redirect guard      FavoriteButton, Favourites tab
 (onboarding / login / home)
```

```
apiServiceProvider (ApiService, dio)
        │
        ├──► catalogProvider (FutureProvider<List<Hotel>>) ──► Home, Map, Favourites
        └──► weatherProvider (FutureProvider<Weather>)     ──► WeatherCard on Home
```

The chain is one way: the screen watches a provider, the provider asks the
service, the service asks the internet. When the answer arrives, Riverpod
rebuilds only the widgets that watch it.

## Folder structure

```
lib/
  main.dart              reads SharedPreferences, starts the app
  app.dart               MaterialApp.router with the theme and the router
  models/                Hotel, Weather, RouteInfo, PhotoViewerArgs, CatalogResult, Booking
  services/              ApiService (dio), hotel_filters.dart (search and sorting),
                         question_assistant.dart (the offline question parser), link_launcher.dart
  providers/             api_providers.dart, auth_provider.dart, favorites_provider.dart,
                         bookings_provider.dart, preferences_provider.dart
  router/                routes.dart (paths and names), app_router.dart (GoRouter + redirect guard)
  screens/               onboarding, sign_up, home, hotel_details, map, favorites, profile,
                         photo_viewer, booking, bookings, assistant
  widgets/               small reusable widgets: HotelCard, MiniHotelCard, HotelPhoto, FavoriteButton,
                         WeatherCard, FilterChips, AreaChips, MapHotelCard, InfoRow, SectionTitle,
                         PhotoGallery, GradientButton, SavedCopyBanner, AssistantCard, LoadingView,
                         ErrorView, EmptyView, MainShell
  theme/                 AppColors, AppTextStyles and ThemeData in one file
```

## How to run

The code is written for a current Flutter: Flutter 3.44 or newer (it was checked
with Flutter 3.50.3 / Dart 3.14.3). Run `flutter --version`; if yours is older,
run `flutter upgrade` first.

1. Put the project in a folder, then copy your `assets/images/` folder into it.
   The photos are not in this archive, and the app will not build without that
   folder: `assets/images/` is listed in `pubspec.yaml`.
2. Open `lib/services/api_service.dart` and replace `USERNAME` in `catalogUrl`
   with your GitHub account, so it points at your own repository:
   `https://raw.githubusercontent.com/USERNAME/dahab_hotels/main/data/dahab_hotels.json`
   The same file is in `data/dahab_hotels.json`, so push it with the code.
   Until you do that the request fails, and the app shows the saved copy from
   `assets/dahab_hotels.json` with the "Saved copy" bar on top. That is the
   offline path working, not the app being broken.
3. `flutter pub get`
4. `flutter run` on a phone (the map route needs a real location), or
   `flutter build apk --release` for the APK.

If `flutter pub get` complains about a package version, run
`flutter pub upgrade` and it will pick versions that fit your Flutter.

## Where each requirement lives

| Requirement | File | What it does |
| --- | --- | --- |
| go_router, named routes | `lib/router/routes.dart`, `lib/router/app_router.dart` | paths and names for onboarding, login, home, map, favourites, profile, details, photos |
| passing data between screens | `lib/router/app_router.dart` (`state.extra`), `lib/screens/hotel_details_screen.dart` | the tapped hotel is sent to the details screen as `extra` |
| route guard with redirect | `lib/router/app_router.dart` | not onboarded -> onboarding, not signed in -> login, signed in -> home |
| dio in a service class | `lib/services/api_service.dart` | `getCatalog()`, `getWeather()`, `getRoute()`, no network code in any widget |
| real API | `lib/services/api_service.dart` | the hotels file from GitHub, Open-Meteo weather, OSRM route |
| second form: booking | `lib/screens/booking_screen.dart`, `lib/providers/bookings_provider.dart` | Form + TextFormField + GlobalKey<FormState>, saved in shared_preferences, listed and cancelled in Profile -> My bookings |
| offline question assistant | `lib/services/question_assistant.dart`, `lib/screens/assistant_screen.dart` | word lists read the sentence, the catalog is filtered and scored, each result gets a reason; no API |
| offline fallback that is not silent | `api_service.dart` (`_readSavedCopy`), `lib/widgets/saved_copy_banner.dart` | if the live list fails, the saved copy is used and the bar says why, with a retry |
| model with fromJson | `lib/models/hotel.dart`, `lib/models/weather.dart` | `Hotel.fromJson`, `Weather.fromJson` |
| loading, error, empty, retry | `lib/widgets/state_views.dart` + every screen | `AsyncValue.when` with `ErrorView(onRetry: () => ref.invalidate(...))` |
| DioException by type | `lib/services/api_service.dart` (`ApiException.messageFor`) | no connection, timeout and server error give different sentences |
| Form + TextFormField + GlobalKey | `lib/screens/sign_up_screen.dart` | one `Form`, three `TextFormField`s, three validators |
| shared_preferences | `lib/providers/auth_provider.dart`, `lib/providers/favorites_provider.dart` | user, onboarding flag and favourites are saved and read at startup |
| ThemeData | `lib/theme/app_theme.dart` | `AppColors`, `AppTextStyles` and the `ThemeData` built from them |
| Image.asset + pubspec | `lib/widgets/hotel_photo.dart`, `pubspec.yaml` | every photo is `Image.asset` from `assets/images/` |
| Riverpod | `lib/providers/` | two `FutureProvider`s, two `Notifier`s, `ConsumerWidget` and `ref.watch` |
| folder structure | `lib/` | models, services, providers, screens, widgets, router, theme |
| const, super.key, `_State`, dispose | all files | const constructors everywhere, `super.key`, `_HomeScreenState` style names, every controller disposed |
