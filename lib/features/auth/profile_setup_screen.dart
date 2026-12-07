import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(authServiceProvider)
          .updateProfile(
            userId: user.id,
            fullName: _nameController.text,
            phone: _phoneController.text,
          );
      ref.invalidate(userProfileProvider);
      final role = ref.read(userRoleProvider).asData?.value ?? 'family';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile setup completed!'),
          backgroundColor: AppColors.success,
        ),
      );
      if (role == 'companion') {
        context.go('/companion');
      } else if (role == 'admin') {
        context.go('/admin/dashboard');
      } else {
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return AppScaffold(
      bannerText: 'Complete Profile • Mitra Care',
      showNavigation: false,
      maxContentWidth: 560,
      body: profileAsync.when(
        loading: () => const SizedBox(
          height: 240,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (e, _) => Text(
          'Error loading profile: $e',
          style: const TextStyle(color: Colors.white),
        ),
        data: (profile) {
          if (!_initialized && profile != null) {
            _nameController.text = profile['full_name'] as String? ?? '';
            _phoneController.text = profile['phone'] as String? ?? '';
            _initialized = true;
          }

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Complete Your Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please confirm your contact details so verified companions and support can coordinate safely.',
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                CustomTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hintText: 'Enter your full name',
                  enabled: !_isSaving,
                  validator: Validators.validateFullName,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hintText: 'Enter your 10-digit phone number',
                  keyboardType: TextInputType.phone,
                  enabled: !_isSaving,
                  validator: Validators.validatePhone,
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 30),
                CustomButton(
                  text: 'Continue to Dashboard',
                  icon: Icons.arrow_forward,
                  isLoading: _isSaving,
                  onPressed: _saveProfile,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
