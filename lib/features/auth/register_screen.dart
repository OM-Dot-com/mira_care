import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedAccountType = 'family'; // only 'family' or 'companion'
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Color _strengthColor(int level) {
    switch (level) {
      case 0:
        return AppColors.error;
      case 1:
        return AppColors.secondary;
      case 2:
        return Colors.lightGreenAccent;
      default:
        return AppColors.success;
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please agree to the Terms of Service and Privacy Policy to continue.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final response = await authService.signUpWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _fullNameController.text,
        phone: _phoneController.text,
        intendedRole: _selectedAccountType,
      );

      if (!mounted) return;

      if (response.session == null && response.user != null) {
        context.go(
          '/verify-email?email=${Uri.encodeComponent(_emailController.text.trim())}',
        );
      } else {
        ref.invalidate(userProfileProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Account created successfully! Welcome to DNM Care.',
              style: TextStyle(fontSize: 16),
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(), style: const TextStyle(fontSize: 16)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = Validators.evaluatePasswordStrength(
      _passwordController.text,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    return AppScaffold(
      bannerText: 'Join DNM Care • Verified Senior Companionship',
      showNavigation: false,
      maxContentWidth: 560,
      headerAction: TextButton(
        onPressed: () => context.go('/login'),
        child: Text(
          'Log In',
          style: TextStyle(color: headingColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Create your\n',
                    style: TextStyle(color: headingColor),
                  ),
                  const TextSpan(
                    text: 'DNM Care account.',
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ],
              ),
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Register as a family member to book visits, or apply as a companion (verified by admin before receiving bookings).',
              style: TextStyle(color: subtitleColor, fontSize: 16, height: 1.55),
            ),
            const SizedBox(height: 24),

            // Safe role choice
            Text(
              'I am registering as',
              style: TextStyle(
                color: headingColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _RoleOptionTile(
                    title: 'Family Member',
                    subtitle: 'Book companions',
                    icon: Icons.family_restroom,
                    selected: _selectedAccountType == 'family',
                    isDark: isDark,
                    onTap: _isLoading
                        ? null
                        : () => setState(() => _selectedAccountType = 'family'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RoleOptionTile(
                    title: 'Companion',
                    subtitle: 'Requires verification',
                    icon: Icons.volunteer_activism,
                    selected: _selectedAccountType == 'companion',
                    isDark: isDark,
                    onTap: _isLoading
                        ? null
                        : () => setState(
                            () => _selectedAccountType = 'companion',
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            CustomTextField(
              controller: _fullNameController,
              label: 'Full Name',
              hintText: 'e.g. Rahul Sharma',
              keyboardType: TextInputType.name,
              enabled: !_isLoading,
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
              hintText: 'e.g. 9876543210',
              keyboardType: TextInputType.phone,
              enabled: !_isLoading,
              validator: Validators.validatePhone,
              prefixIcon: const Icon(
                Icons.phone_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),

            CustomTextField(
              controller: _emailController,
              label: 'Email Address',
              hintText: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              enabled: !_isLoading,
              validator: Validators.validateEmail,
              prefixIcon: const Icon(
                Icons.email_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),

            CustomTextField(
              controller: _passwordController,
              label: 'Password',
              hintText: 'Minimum 6 characters',
              obscureText: _obscurePassword,
              enabled: !_isLoading,
              validator: Validators.validatePassword,
              onChanged: (_) => setState(() {}),
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: AppColors.primary,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.primary,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),

            if (_passwordController.text.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: strength.progress,
                        minHeight: 7,
                        backgroundColor: isDark
                            ? Colors.white24
                            : Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _strengthColor(strength.level),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Strength: ${strength.label}',
                    style: TextStyle(
                      color: _strengthColor(strength.level),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),

            CustomTextField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              hintText: 'Re-enter your password',
              obscureText: _obscureConfirm,
              enabled: !_isLoading,
              validator: (val) => Validators.validateConfirmPassword(
                val,
                _passwordController.text,
              ),
              prefixIcon: const Icon(
                Icons.lock_reset_outlined,
                color: AppColors.primary,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.primary,
                ),
                onPressed: () {
                  setState(() => _obscureConfirm = !_obscureConfirm);
                },
              ),
            ),
            const SizedBox(height: 20),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'I agree to the Terms of Service & Privacy Policy',
                style: TextStyle(
                  color: headingColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: _agreedToTerms,
              activeColor: AppColors.primary,
              onChanged: _isLoading
                  ? null
                  : (v) => setState(() => _agreedToTerms = v ?? false),
            ),
            const SizedBox(height: 24),

            CustomButton(
              text: 'Create Account',
              icon: Icons.person_add_outlined,
              isLoading: _isLoading,
              onPressed: _handleRegister,
            ),
            const SizedBox(height: 20),

            Center(
              child: TextButton(
                onPressed: _isLoading ? null : () => context.go('/login'),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(color: subtitleColor, fontSize: 16),
                      ),
                      const TextSpan(
                        text: 'Log In',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RoleOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback? onTap;

  const _RoleOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondary
              : (isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.secondary
                : (isDark ? AppColors.darkBorder : Colors.grey.shade300),
            width: 2,
          ),
          boxShadow: [
            if (!selected)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.darkText : AppColors.primary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: selected
                    ? AppColors.darkText
                    : (isDark ? Colors.white : AppColors.darkText),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: selected
                    ? AppColors.darkText
                    : (isDark
                          ? AppColors.darkSecondaryText
                          : AppColors.greyText),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
