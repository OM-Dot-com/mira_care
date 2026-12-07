import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../services/family_profile_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isSaving = false;
  bool _isInitialized = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _populateFields(Map<String, dynamic>? profile) {
    if (!_isInitialized && profile != null) {
      _fullNameController.text = profile['full_name'] as String? ?? '';
      _phoneController.text = profile['phone'] as String? ?? '';
      _isInitialized = true;
    }
  }

  Future<void> _handleSave(String userId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(authServiceProvider)
          .updateProfile(
            userId: userId,
            fullName: _fullNameController.text,
            phone: _phoneController.text,
          );
      ref.invalidate(userProfileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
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

  Future<void> _showAddAddressDialog(String userId) async {
    final labelCtrl = TextEditingController(text: 'Parents Home');
    final addrCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final pinCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Add Saved Address',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: labelCtrl,
                label: 'Label',
                hintText: 'Home / Parents Home',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: addrCtrl,
                label: 'Address Line',
                hintText: 'House no, street, locality',
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: cityCtrl,
                label: 'City',
                hintText: 'City',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: pinCtrl,
                label: 'PIN Code',
                hintText: '6 digits',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (addrCtrl.text.trim().isEmpty) return;
              await ref
                  .read(familyProfileServiceProvider)
                  .addAddress(
                    userId: userId,
                    label: labelCtrl.text,
                    addressLine: addrCtrl.text,
                    city: cityCtrl.text,
                    pincode: pinCtrl.text,
                  );
              ref.invalidate(userAddressesProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSeniorDialog(String familyId) async {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final prefCtrl = TextEditingController();
    final emgNameCtrl = TextEditingController();
    final emgPhoneCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Add Senior Citizen Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameCtrl,
                label: 'Senior Name',
                hintText: 'Full name',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: ageCtrl,
                label: 'Age',
                hintText: 'e.g. 72',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: phoneCtrl,
                label: 'Phone Number',
                hintText: 'Optional phone',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: addrCtrl,
                label: 'Address',
                hintText: 'Where care is needed',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: prefCtrl,
                label: 'Special Preferences / Medical Notes',
                hintText: 'e.g. wheelchair assistance, soft-spoken',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: emgNameCtrl,
                label: 'Emergency Contact Name',
                hintText: 'Family member name',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: emgPhoneCtrl,
                label: 'Emergency Contact Phone',
                hintText: '10-digit mobile number',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final age = int.tryParse(ageCtrl.text.trim()) ?? 70;
              if (nameCtrl.text.trim().isEmpty) return;
              await ref
                  .read(familyProfileServiceProvider)
                  .upsertSeniorProfile(
                    familyId: familyId,
                    fullName: nameCtrl.text,
                    age: age,
                    phone: phoneCtrl.text,
                    address: addrCtrl.text,
                    specialPreferences: prefCtrl.text,
                    emergencyContactName: emgNameCtrl.text,
                    emergencyContactPhone: emgPhoneCtrl.text,
                  );
              ref.invalidate(seniorProfilesProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Senior'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final seniorsAsync = ref.watch(seniorProfilesProvider);
    final addressesAsync = ref.watch(userAddressesProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    return AppScaffold(
      bannerText: 'My Account • DNM Care Profile',
      maxContentWidth: 760,
      body: profileAsync.when(
        loading: () => const SizedBox(
          height: 300,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (err, _) => SectionCard(
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(
                'Failed to load profile.\n$err',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(userProfileProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (profile) {
          if (user == null) {
            return const Center(
              child: Text(
                'No user signed in.',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          _populateFields(profile);
          final role = profile?['role'] as String? ?? 'family';
          final email = user.email ?? 'No email provided';

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Account Profile',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        role.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage your account details and saved preferences.',
                  style: TextStyle(color: subtitleColor, fontSize: 15),
                ),
                const SizedBox(height: 16),

                // Personal Details Card
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personal Information',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Email Address (Read-only)',
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _fullNameController,
                        label: 'Full Name',
                        hintText: 'Enter your full name',
                        validator: Validators.validateFullName,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        hintText: '10-digit mobile number',
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: 'Save Profile Changes',
                          isLoading: _isSaving,
                          onPressed: () => _handleSave(user.id),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Senior Profiles Section (For Family)
                if (role == 'family') ...[
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text(
                        'Senior Citizens in Care',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _showAddSeniorDialog(profile?['id'] ?? user.id),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Senior'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  seniorsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.secondary,
                      ),
                    ),
                    error: (e, _) => Text('Error loading seniors: $e'),
                    data: (seniors) {
                      if (seniors.isEmpty) {
                        return SectionCard(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.elderly,
                                  color: AppColors.primary,
                                  size: 32,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'No senior profiles added yet. Add your parents or grandparents to streamline bookings.',
                                    style: TextStyle(
                                      color: subtitleColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: seniors.map((s) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: SectionCard(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.fullName,
                                          style: TextStyle(
                                            color: headingColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Age: ${s.age} • ${s.phone ?? 'No phone'}',
                                          style: TextStyle(
                                            color: subtitleColor,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (s.specialPreferences != null &&
                                            s.specialPreferences!
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Notes: ${s.specialPreferences}',
                                            style: TextStyle(
                                              color: subtitleColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Saved Addresses Section
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Text(
                      'Saved Addresses',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddAddressDialog(user.id),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Address'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                addressesAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondary,
                    ),
                  ),
                  error: (e, _) => Text('Error loading addresses: $e'),
                  data: (addrs) {
                    if (addrs.isEmpty) {
                      return SectionCard(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: AppColors.primary,
                                size: 32,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'No saved addresses yet. Add your parents\' location for quick booking selection.',
                                  style: TextStyle(
                                    color: subtitleColor,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: addrs.map((a) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: SectionCard(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.home,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.label,
                                        style: TextStyle(
                                          color: headingColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        a.fullAddress,
                                        style: TextStyle(
                                          color: subtitleColor,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
