import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/admin/admin_dashboard.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/profile_setup_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/reset_password_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/auth/welcome_screen.dart';
import '../../features/booking/booking_details.dart';
import '../../features/booking/booking_list_screen.dart';
import '../../features/booking/booking_screen.dart';
import '../../features/booking/payment_screen.dart';
import '../../features/booking/review_screen.dart';
import '../../features/booking/services_screen.dart';
import '../../features/companion_app/companion_availability_screen.dart';
import '../../features/companion_app/companion_home_screen.dart';
import '../../features/companion_app/companion_onboarding_screen.dart';
import '../../features/companion_app/shift_details_screen.dart';
import '../../features/companions/companion_list_screen.dart';
import '../../features/companions/companion_profile_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/payments/payment_screen.dart';
import '../../features/profile/privacy_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/safety_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/profile/support_screen.dart';
import '../../features/profile/terms_screen.dart';
import '../../features/tracking/tracking_screen.dart';
import '../../services/auth_service.dart';

class GoRouterRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  GoRouterRefreshNotifier(Stream<AuthState> stream) {
    _subscription = stream.asBroadcastStream().listen(
      (AuthState _) => notifyListeners(),
    );
  }

  void refresh() => notifyListeners();

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authStream = Supabase.instance.client.auth.onAuthStateChange;
  final refreshNotifier = GoRouterRefreshNotifier(authStream);

  ref.listen<AsyncValue<String?>>(userRoleProvider, (_, _) {
    refreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF4A1685),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off, color: Color(0xFFF2A33A), size: 56),
              const SizedBox(height: 16),
              Text(
                'Page not found: ${state.uri}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Go to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return ForgotPasswordScreen(initialEmail: email);
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return VerifyEmailScreen(email: email);
        },
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/services',
        builder: (context, state) => const ServicesScreen(),
      ),
      GoRoute(
        path: '/companions',
        builder: (context, state) => const CompanionListScreen(),
      ),
      GoRoute(
        path: '/companions/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CompanionProfileScreen(companionId: id);
        },
      ),
      GoRoute(
        path: '/book',
        builder: (context, state) {
          final serviceId = state.uri.queryParameters['serviceId'];
          final companionId = state.uri.queryParameters['companionId'];
          return BookingScreen(
            initialServiceId: serviceId,
            initialCompanionId: companionId,
          );
        },
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, state) => const BookingListScreen(),
      ),
      GoRoute(
        path: '/booking-details',
        builder: (context, state) {
          final id = state.uri.queryParameters['id'];
          if (id != null && id.isNotEmpty) {
            return BookingDetailsScreen(bookingId: id);
          }
          return const BookingListScreen();
        },
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BookingDetailsScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/bookings/:id/pay',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PaymentScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: '/bookings/:id/review',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final serviceName = state.uri.queryParameters['service'] ?? 'Visit';
          return ReviewScreen(bookingId: id, serviceName: serviceName);
        },
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) => const PaymentHistoryScreen(),
      ),
      GoRoute(
        path: '/tracking',
        builder: (context, state) => const TrackingScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(path: '/terms', builder: (context, state) => const TermsScreen()),
      GoRoute(
        path: '/safety',
        builder: (context, state) => const SafetyScreen(),
      ),
      GoRoute(
        path: '/companion',
        builder: (context, state) => const CompanionOnboardingScreen(),
      ),
      GoRoute(
        path: '/companion/home',
        builder: (context, state) => const CompanionHomeScreen(),
      ),
      GoRoute(
        path: '/companion/dashboard',
        builder: (context, state) => const CompanionHomeScreen(),
      ),
      GoRoute(
        path: '/companion/availability',
        builder: (context, state) => const CompanionAvailabilityScreen(),
      ),
      GoRoute(
        path: '/companion/shifts/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ShiftDetailsScreen(shiftId: id);
        },
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const AdminDashboard(),
      ),
    ],
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isLoggedIn = session != null;
      final userRole = ref.read(userRoleProvider).asData?.value;
      final location = state.matchedLocation;

      const publicRoutes = {
        '/splash',
        '/welcome',
        '/login',
        '/register',
        '/forgot-password',
        '/verify-email',
        '/privacy',
        '/terms',
        '/safety',
        '/support',
      };

      if (!isLoggedIn) {
        if (publicRoutes.contains(location)) return null;
        return '/welcome';
      }

      if (location == '/splash') return null;

      if (userRole == null) {
        return null;
      }

      if (location == '/welcome' ||
          location == '/login' ||
          location == '/register' ||
          location == '/forgot-password' ||
          location == '/verify-email') {
        if (userRole == 'companion') return '/companion/dashboard';
        if (userRole == 'admin') return '/admin/dashboard';
        return '/dashboard';
      }

      // Shared authenticated routes allowed across roles
      if (location == '/profile' ||
          location == '/profile-setup' ||
          location == '/reset-password' ||
          location == '/settings' ||
          location == '/support' ||
          location == '/notifications' ||
          location == '/privacy' ||
          location == '/terms' ||
          location == '/safety') {
        return null;
      }

      if (userRole == 'family') {
        if (location.startsWith('/companion') ||
            location.startsWith('/admin')) {
          return '/dashboard';
        }
      } else if (userRole == 'companion') {
        if (location == '/' ||
            location == '/dashboard' ||
            location.startsWith('/admin')) {
          return '/companion/dashboard';
        }
      } else if (userRole == 'admin') {
        if (location == '/' ||
            location == '/dashboard' ||
            location.startsWith('/companion')) {
          return '/admin/dashboard';
        }
      }

      return null;
    },
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
