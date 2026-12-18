import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/booking_flow/presentation/booking_confirmation_screen.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/admin/presentation/admin_destinations_screen.dart';
import '../../features/admin/presentation/admin_trips_screen.dart';
import '../../features/booking_flow/presentation/booking_form_screen.dart';
import '../../features/booking_flow/presentation/booking_payment_screen.dart';
import '../../features/booking_flow/presentation/booking_review_screen.dart';
import '../../features/bookings/presentation/booking_details_screen.dart';
import '../../features/bookings/presentation/my_bookings_screen.dart';
import '../../features/destinations/presentation/destination_details_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/favorites/presentation/saved_destinations_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/trips/presentation/trip_details_screen.dart';

/// Route paths. Only ids appear in URLs, never personal data.
abstract final class AppRoutes {
  static const home = '/home';
  static const explore = '/explore';
  static const bookings = '/bookings';
  static const profile = '/profile';
  static const admin = '/admin';
  static const adminDestinations = '/admin/destinations';
  static const adminTrips = '/admin/trips';

  static String destination(String id) => '/destination/$id';
  static String trip(String id) => '/trip/$id';
  static String book(String tripId) => '/trip/$tripId/book';
  static String review(String tripId) => '/trip/$tripId/book/review';
  static String payment(String tripId) => '/trip/$tripId/book/payment';
  static String confirmation(String bookingId) =>
      '/booking/confirmation/$bookingId';
  static String booking(String id) => '/bookings/$id';
  static const editProfile = '/profile/edit';
  static const saved = '/saved';
  static const settings = '/settings';
  static const about = '/settings/about';
}

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (_, _) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookings,
                builder: (_, _) => const MyBookingsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => BookingDetailsScreen(
                      bookingId: s.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const EditProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, _) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDestinations,
        builder: (_, _) => const AdminDestinationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminTrips,
        builder: (_, _) => const AdminTripsScreen(),
      ),
      GoRoute(
        path: '/destination/:id',
        builder: (_, s) => DestinationDetailsScreen(
          destinationId: s.pathParameters['id']!,
          heroTag: s.extra is String ? s.extra! as String : null,
        ),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (_, s) => TripDetailsScreen(tripId: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'book',
            builder: (_, s) =>
                BookingFormScreen(tripId: s.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'review',
                builder: (_, s) =>
                    BookingReviewScreen(tripId: s.pathParameters['id']!),
              ),
              GoRoute(
                path: 'payment',
                builder: (_, s) =>
                    BookingPaymentScreen(tripId: s.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/booking/confirmation/:id',
        builder: (_, s) =>
            BookingConfirmationScreen(bookingId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.saved,
        builder: (_, _) => const SavedDestinationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
