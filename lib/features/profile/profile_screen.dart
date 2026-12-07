import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../services/family_profile_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';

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
                label: 'Phone',
                hintText: '10-digit phone',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: addrCtrl,
                label: 'Address',
                hintText: 'Residence address',
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: prefCtrl,
                label: 'Assistance Preferences',
                hintText: 'Wheelchair, language, pace...',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: emgNameCtrl,
                label: 'Emergency Contact Name',
                hintText: 'Contact name',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: emgPhoneCtrl,
                label: 'Emergency Contact Phone',
                hintText: 'Phone number',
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

    return AppScaffold(
      bannerText: 'My Account • Mitra Care Profile',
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
                style: TextStyle(color: Colors.white, fontSize: 18),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Account Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    StatusChip(status: role),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Manage your personal info, saved addresses, senior citizen profiles, and security.',
                  style: TextStyle(color: AppColors.cream, fontSize: 16),
                ),
                const SizedBox(height: 24),

                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Email Address',
                        style: TextStyle(
                          color: AppColors.greyText,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                CustomTextField(
                  controller: _fullNameController,
                  label: 'Full Name',
                  hintText: 'Enter your full name',
                  validator: Validators.validateFullName,
                  enabled: !_isSaving,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hintText: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  validator: Validators.validatePhone,
                  enabled: !_isSaving,
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 18),

                CustomButton(
                  text: 'Save Profile Changes',
                  isLoading: _isSaving,
                  onPressed: () => _handleSave(user.id),
                ),

                if (role == 'family') ...[
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Senior Profiles',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showAddSeniorDialog(user.id),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Senior'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  seniorsAsync.when(
                    loading: () => const Text(
                      'Loading...',
                      style: TextStyle(color: Colors.white),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (seniors) {
                      if (seniors.isEmpty) {
                        return const SectionCard(
                          child: Text(
                            'No saved senior profiles yet. Save details to auto-fill future bookings.',
                          ),
                        );
                      }
                      return Column(
                        children: seniors.map((s) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SectionCard(
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.elderly,
                                  color: AppColors.primary,
                                ),
                                title: Text(
                                  '${s.fullName} (${s.age} yrs)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  [s.phone, s.address]
                                      .where((e) => e != null && e.isNotEmpty)
                                      .join(' • '),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.error,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(familyProfileServiceProvider)
                                        .deleteSeniorProfile(s.id);
                                    ref.invalidate(seniorProfilesProvider);
                                  },
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Saved Addresses',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showAddAddressDialog(user.id),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        icon: const Icon(Icons.add_location_alt, size: 18),
                        label: const Text('Add Address'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  addressesAsync.when(
                    loading: () => const Text(
                      'Loading...',
                      style: TextStyle(color: Colors.white),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (addresses) {
                      if (addresses.isEmpty) {
                        return const SectionCard(
                          child: Text('No saved addresses yet.'),
                        );
                      }
                      return Column(
                        children: addresses.map((a) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SectionCard(
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.location_on_outlined,
                                  color: AppColors.primary,
                                ),
                                title: Text(
                                  a.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(a.fullAddress),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.error,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(familyProfileServiceProvider)
                                        .deleteAddress(a.id);
                                    ref.invalidate(userAddressesProvider);
                                  },
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],

                if (role == 'companion') ...[
                  const SizedBox(height: 24),
                  SectionCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.primary,
                          ),
                          title: const Text(
                            'Companion Bio, Skills & Docs',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/companion'),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(
                            Icons.calendar_month,
                            color: AppColors.primary,
                          ),
                          title: const Text(
                            'Manage Weekly Availability',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/companion/availability'),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                SectionCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.lock_reset,
                          color: AppColors.primary,
                        ),
                        title: const Text(
                          'Change Password',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/reset-password'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.settings_outlined,
                          color: AppColors.primary,
                        ),
                        title: const Text(
                          'App Settings & Policies',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/settings'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: OutlinedButton.icon(
                    onPressed: () => ref.read(authServiceProvider).signOut(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error, width: 2),
                    ),
                    icon: const Icon(Icons.logout, color: AppColors.error),
                    label: const Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
