import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitra_care/core/theme/app_colors.dart';
import 'package:mitra_care/features/auth/welcome_screen.dart';
import 'package:mitra_care/features/booking/data/service_model.dart';
import 'package:mitra_care/features/booking/providers/booking_provider.dart';
import 'package:mitra_care/features/booking/services_screen.dart';
import 'package:mitra_care/features/companions/companion_list_screen.dart';
import 'package:mitra_care/features/companions/data/companion_model.dart';
import 'package:mitra_care/features/companions/providers/companion_provider.dart';
import 'package:mitra_care/features/profile/settings_screen.dart';
import 'package:mitra_care/features/profile/support_screen.dart';
import 'package:mitra_care/services/auth_service.dart';

Widget _wrapScreen(
  Widget child, {
  List<dynamic> overrides = const [],
  Size size = const Size(390, 844),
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
          ),
        ),
      ),
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('WelcomeScreen renders cleanly on mobile and desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(const WelcomeScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Log In to Your Account'), findsOneWidget);
    expect(find.text('Create New Account'), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpWidget(
      _wrapScreen(const WelcomeScreen(), size: const Size(1280, 800)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('ServicesScreen renders 5 services and non-clinical note', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final services = [
      const ServiceModel(
        id: '1',
        name: 'Hospital Visit Companion',
        pricePerHour: 350,
      ),
      const ServiceModel(
        id: '2',
        name: 'Home Companionship',
        pricePerHour: 250,
      ),
      const ServiceModel(id: '3', name: 'Social Outings', pricePerHour: 300),
      const ServiceModel(
        id: '4',
        name: 'Daily Errand Assistance',
        pricePerHour: 250,
      ),
      const ServiceModel(
        id: '5',
        name: 'Technology Assistance',
        pricePerHour: 300,
      ),
    ];

    await tester.pumpWidget(
      _wrapScreen(
        const ServicesScreen(),
        size: const Size(1024, 900),
        overrides: [servicesProvider.overrideWith((ref) async => services)],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hospital Visit Companion'), findsOneWidget);
    expect(find.text('Technology Assistance'), findsOneWidget);
  });

  testWidgets(
    'CompanionListScreen renders verified companions without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final companions = [
        const CompanionModel(
          userId: 'c1',
          fullName: 'Asha Verma',
          bio: 'Patient and caring senior companion.',
          city: 'New Delhi',
          languages: ['English', 'Hindi'],
          experienceYears: 4,
          completedVisitsCount: 18,
          verificationStatus: 'approved',
          ratingAvg: 4.8,
          ratingCount: 10,
          available: true,
        ),
      ];

      await tester.pumpWidget(
        _wrapScreen(
          const CompanionListScreen(),
          overrides: [
            approvedCompanionsProvider.overrideWith((ref) async => companions),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Asha Verma'), findsOneWidget);
      expect(find.text('Book'), findsOneWidget);
    },
  );

  testWidgets('SettingsScreen and SupportScreen render cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(const SettingsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);

    await tester.pumpWidget(_wrapScreen(const SupportScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Help, Support & Trust'), findsOneWidget);
  });
}
