import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitra_care/core/theme/app_colors.dart';
import 'package:mitra_care/features/booking/booking_list_screen.dart';
import 'package:mitra_care/features/booking/data/booking_model.dart';
import 'package:mitra_care/features/booking/providers/booking_provider.dart';
import 'package:mitra_care/services/auth_service.dart';

Widget _wrapWithAppTheme(
  Widget child, {
  required List<dynamic> overrides,
  Size viewportSize = const Size(390, 844),
}) {
  return ProviderScope(
    overrides: [
      currentUserProvider.overrideWith((ref) => null),
      userRoleProvider.overrideWith((ref) async => null),
      ...overrides,
    ],
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        scaffoldBackgroundColor: AppColors.primary,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.darkText,
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(35),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      home: MediaQuery(
        data: MediaQueryData(size: viewportSize),
        child: child,
      ),
    ),
  );
}

void main() {
  group('BookingListScreen rendering tests', () {
    testWidgets('renders empty state without layout errors on mobile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapWithAppTheme(
          const BookingListScreen(),
          overrides: [
            myBookingsProvider.overrideWith((ref) async => <BookingModel>[]),
          ],
          viewportSize: const Size(360, 800),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('Book New'), findsOneWidget);
      expect(find.text('No upcoming visits scheduled'), findsOneWidget);

      await tester.tap(find.text('Past Visits'));
      await tester.pumpAndSettle();
      expect(find.text('No past visit records'), findsOneWidget);
    });

    testWidgets('renders populated bookings on desktop without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final booking = BookingModel(
        id: 'booking-123',
        familyId: 'family-1',
        service: 'Hospital Visit Companion',
        startTime: DateTime(2026, 12, 10, 10, 0),
        endTime: DateTime(2026, 12, 10, 13, 0),
        address: 'AIIMS Outpatient Department, Ansari Nagar East, New Delhi',
        totalAmount: 1050,
        status: 'confirmed',
        paymentStatus: 'unpaid',
        createdAt: DateTime(2026, 12, 7, 9, 0),
      );

      await tester.pumpWidget(
        _wrapWithAppTheme(
          const BookingListScreen(),
          overrides: [
            myBookingsProvider.overrideWith((ref) async => [booking]),
          ],
          viewportSize: const Size(1280, 800),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hospital Visit Companion'), findsOneWidget);
      expect(find.text('₹1050'), findsOneWidget);
      expect(find.text('CONFIRMED'), findsOneWidget);
    });

    testWidgets('renders loading state cleanly', (tester) async {
      final completer = Completer<List<BookingModel>>();

      await tester.pumpWidget(
        _wrapWithAppTheme(
          const BookingListScreen(),
          overrides: [
            myBookingsProvider.overrideWith((ref) => completer.future),
          ],
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders error state cleanly', (tester) async {
      await tester.pumpWidget(
        _wrapWithAppTheme(
          const BookingListScreen(),
          overrides: [
            myBookingsProvider.overrideWith((ref) async {
              throw 'Network unreachable';
            }),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Failed to load bookings.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
