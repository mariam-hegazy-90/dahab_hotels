import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../models/photo_viewer_args.dart';
import '../providers/auth_provider.dart';
import '../screens/assistant_screen.dart';
import '../screens/booking_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/hotel_details_screen.dart';
import '../screens/hotel_not_found_screen.dart';
import '../screens/map_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/photo_viewer_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/sign_up_screen.dart';
import '../widgets/main_shell.dart';
import 'routes.dart';

/// Builds the router once, and keeps it in sync with the auth state.
final routerProvider = Provider<GoRouter>((ref) {
  // The router does not rebuild by itself, so this notifier tells it
  // "the auth state changed, check the guard again".
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,

    // The guard. It runs before every navigation and returns the place
    // the person is allowed to be in, or null to let the move happen.
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;
      final onOnboarding = location == AppRoutes.onboarding;
      final onLogin = location == AppRoutes.login;

      if (!auth.hasOnboarded) {
        return onOnboarding ? null : AppRoutes.onboarding;
      }
      if (!auth.isSignedIn) {
        return onLogin ? null : AppRoutes.login;
      }
      if (onLogin || onOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },

    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.root,
        redirect: (context, state) => AppRoutes.home,
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const SignUpScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.map,
                name: AppRoutes.mapName,
                builder: (context, state) => const MapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.favourites,
                name: AppRoutes.favouritesName,
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.assistant,
        name: AppRoutes.assistantName,
        builder: (context, state) => const AssistantScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookings,
        name: AppRoutes.bookingsName,
        builder: (context, state) => const BookingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.booking,
        name: AppRoutes.bookingName,
        builder: (context, state) {
          final hotel = state.extra;
          if (hotel is! Hotel) return const HotelNotFoundScreen();
          return BookingScreen(hotel: hotel);
        },
      ),
      GoRoute(
        path: AppRoutes.details,
        name: AppRoutes.detailsName,
        builder: (context, state) {
          final hotel = state.extra;
          if (hotel is! Hotel) return const HotelNotFoundScreen();
          return HotelDetailsScreen(hotel: hotel);
        },
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.photos,
            name: AppRoutes.photosName,
            builder: (context, state) {
              final args = state.extra;
              if (args is! PhotoViewerArgs) return const HotelNotFoundScreen();
              return PhotoViewerScreen(args: args);
            },
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
