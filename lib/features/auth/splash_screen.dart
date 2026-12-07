import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/logo_widget.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveRoute());
  }

  Future<void> _resolveRoute() async {
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final user = ref.read(currentUserProvider);
    if (user == null) {
      context.go('/welcome');
      return;
    }

    final profile = await ref.read(authServiceProvider).getProfile(user.id);
    if (!mounted) return;

    final role = profile?['role'] as String? ?? 'family';
    if (role == 'admin') {
      context.go('/admin/dashboard');
    } else if (role == 'companion') {
      context.go('/companion/dashboard');
    } else {
      final fullName = (profile?['full_name'] as String? ?? '').trim();
      final phone = (profile?['phone'] as String? ?? '').trim();
      if (fullName.isEmpty || phone.isEmpty) {
        context.go('/profile-setup');
      } else {
        context.go('/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              LogoWidget(
                iconSize: 56,
                fontSize: 34,
                textColor: Colors.white,
                iconColor: AppColors.secondary,
              ),
              SizedBox(height: 12),
              Text(
                'Verified Senior Companionship',
                style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 32),
              CircularProgressIndicator(color: AppColors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
