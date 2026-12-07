import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/companion_app_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';

final companionAppServiceProvider = Provider<CompanionAppService>((ref) {
  return CompanionAppService(Supabase.instance.client);
});

final companionDetailsProvider = FutureProvider<Map<String, dynamic>?>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(companionAppServiceProvider).fetchCompanionDetails(user.id);
});

final companionDocumentsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(companionAppServiceProvider).fetchMyDocuments(user.id);
});

class CompanionOnboardingScreen extends ConsumerStatefulWidget {
  const CompanionOnboardingScreen({super.key});

  @override
  ConsumerState<CompanionOnboardingScreen> createState() =>
      _CompanionOnboardingScreenState();
}

class _CompanionOnboardingScreenState
    extends ConsumerState<CompanionOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();
  final _languagesController = TextEditingController();
  final _experienceController = TextEditingController(text: '1');

  final List<String> _availableSkills = [
    'Hospital visit assistance',
    'Mobility & Wheelchair support',
    'Technology & Smartphone help',
    'Reading & Conversation',
    'Daily errands & Pharmacy',
  ];

  final List<String> _serviceCategories = [
    AppStrings.hospitalVisit,
    AppStrings.homeCompanionship,
    AppStrings.socialOutings,
    AppStrings.dailyErrands,
    AppStrings.techAssistance,
  ];

  final List<String> _selectedSkills = [];
  final List<String> _selectedCategories = [];

  bool _isSaving = false;
  bool _initialized = false;

  String? _idProofName;
  PlatformFile? _idProofFile;
  String? _policeName;
  PlatformFile? _policeFile;
  String? _photoName;
  PlatformFile? _photoFile;
  String? _existingPhotoUrl;

  @override
  void dispose() {
    _bioController.dispose();
    _cityController.dispose();
    _languagesController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _populateExisting(Map<String, dynamic>? data) {
    if (!_initialized && data != null) {
      _bioController.text = data['bio'] as String? ?? '';
      _cityController.text = data['city'] as String? ?? '';
      _experienceController.text = (data['experience_years'] as int? ?? 0)
          .toString();
      _existingPhotoUrl = data['photo_url'] as String?;
      final langs =
          (data['languages'] as List?)?.map((e) => e.toString()).join(', ') ??
          '';
      _languagesController.text = langs;
      final skills =
          (data['skills'] as List?)?.map((e) => e.toString()).toList() ?? [];
      _selectedSkills
        ..clear()
        ..addAll(skills);
      final cats =
          (data['service_categories'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      _selectedCategories
        ..clear()
        ..addAll(cats);
      _initialized = true;
    }
  }

  Future<void> _pickFile(String docType) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: docType == 'photo'
            ? ['jpg', 'jpeg', 'png', 'webp']
            : ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
        withData: true,
      );

      if (result != null && result.files.single.bytes != null) {
        final file = result.files.single;
        if (file.size > 5 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File exceeds 5MB size limit.'),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }

        setState(() {
          if (docType == 'id_proof') {
            _idProofFile = file;
            _idProofName = file.name;
          } else if (docType == 'police_verification') {
            _policeFile = file;
            _policeName = file.name;
          } else if (docType == 'photo') {
            _photoFile = file;
            _photoName = file.name;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleSubmit(String userId) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one skill.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final service = ref.read(companionAppServiceProvider);
      final languagesList = _languagesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      String? uploadedPhotoUrl = _existingPhotoUrl;
      if (_photoFile?.bytes != null) {
        try {
          uploadedPhotoUrl = await service.uploadProfilePhoto(
            userId: userId,
            fileBytes: _photoFile!.bytes!,
            fileName: _photoName ?? 'avatar.jpg',
          );
        } catch (_) {
          // Keep existing URL if profile-images bucket isn't pushed yet
        }
        await service.uploadCompanionDocument(
          userId: userId,
          docType: 'photo',
          fileBytes: _photoFile!.bytes!,
          fileName: _photoName ?? 'photo.jpg',
        );
      }

      await service.saveCompanionOnboarding(
        userId: userId,
        bio: _bioController.text,
        city: _cityController.text,
        languages: languagesList,
        skills: _selectedSkills,
        experienceYears: int.tryParse(_experienceController.text.trim()) ?? 0,
        serviceCategories: _selectedCategories,
        photoUrl: uploadedPhotoUrl,
      );

      if (_idProofFile?.bytes != null) {
        await service.uploadCompanionDocument(
          userId: userId,
          docType: 'id_proof',
          fileBytes: _idProofFile!.bytes!,
          fileName: _idProofName ?? 'id_proof.jpg',
        );
      }
      if (_policeFile?.bytes != null) {
        await service.uploadCompanionDocument(
          userId: userId,
          docType: 'police_verification',
          fileBytes: _policeFile!.bytes!,
          fileName: _policeName ?? 'police.jpg',
        );
      }

      ref.invalidate(companionDetailsProvider);
      ref.invalidate(companionDocumentsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Companion profile & verification documents saved!'),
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final detailsAsync = ref.watch(companionDetailsProvider);
    final docsAsync = ref.watch(companionDocumentsProvider);

    return AppScaffold(
      bannerText: 'Companion Portal • Profile & Verification',
      maxContentWidth: 780,
      body: detailsAsync.when(
        loading: () => const SizedBox(
          height: 300,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (err, _) =>
            Text('Error: $err', style: const TextStyle(color: Colors.white)),
        data: (details) {
          if (user == null) return const Text('Please log in.');
          _populateExisting(details);

          final verificationStatus =
              details?['verification_status'] as String? ?? 'pending';
          final uploadedDocs = docsAsync.asData?.value ?? [];

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Companion Profile & Verification',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusChip(status: verificationStatus),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  verificationStatus == 'approved'
                      ? 'Your companion account is admin-verified. Keep your profile, skills, and availability up to date.'
                      : 'Complete your profile and submit ID & background documents. An administrator must approve your account before you can accept bookings.',
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                if (verificationStatus == 'approved') ...[
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Dashboard',
                          onPressed: () => context.go('/companion/dashboard'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.go('/companion/availability'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.secondary),
                            minimumSize: const Size(0, 62),
                          ),
                          icon: const Icon(Icons.calendar_month),
                          label: const Text('Availability'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                CustomTextField(
                  controller: _cityController,
                  label: 'Service Area / City',
                  hintText: 'e.g. Delhi NCR, South Mumbai, Bengaluru',
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'City is required'
                      : null,
                  prefixIcon: const Icon(
                    Icons.location_city,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _experienceController,
                        label: 'Experience (Years)',
                        hintText: 'e.g. 3',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        controller: _languagesController,
                        label: 'Languages Spoken',
                        hintText: 'e.g. English, Hindi, Marathi',
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Languages required'
                            : null,
                        prefixIcon: const Icon(
                          Icons.language,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                CustomTextField(
                  controller: _bioController,
                  label: 'Short Biography',
                  hintText: 'Describe your experience supporting seniors, hobbies, and strengths...',
                  maxLines: 4,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Bio is required'
                      : null,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Service Categories You Offer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SectionCard(
                  child: Column(
                    children: _serviceCategories.map((cat) {
                      final selected = _selectedCategories.contains(cat);
                      return CheckboxListTile(
                        title: Text(
                          cat,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        value: selected,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedCategories.add(cat);
                            } else {
                              _selectedCategories.remove(cat);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Select Your Skills',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SectionCard(
                  child: Column(
                    children: _availableSkills.map((skill) {
                      final isSelected = _selectedSkills.contains(skill);
                      return CheckboxListTile(
                        title: Text(
                          skill,
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: isSelected,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedSkills.add(skill);
                            } else {
                              _selectedSkills.remove(skill);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Verification Documents & Profile Photo (Max 5MB)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _DocumentUploadTile(
                  title: 'Profile Photograph',
                  fileName:
                      _photoName ??
                      (_existingPhotoUrl != null ? 'Uploaded' : null),
                  onPick: () => _pickFile('photo'),
                ),
                const SizedBox(height: 12),
                _DocumentUploadTile(
                  title: 'Government ID Proof',
                  fileName:
                      _idProofName ??
                      (uploadedDocs.any((d) => d['doc_type'] == 'id_proof')
                          ? 'Previously submitted'
                          : null),
                  onPick: () => _pickFile('id_proof'),
                ),
                const SizedBox(height: 12),
                _DocumentUploadTile(
                  title: 'Police Verification Certificate',
                  fileName:
                      _policeName ??
                      (uploadedDocs.any(
                            (d) => d['doc_type'] == 'police_verification',
                          )
                          ? 'Previously submitted'
                          : null),
                  onPick: () => _pickFile('police_verification'),
                ),

                const SizedBox(height: 28),

                CustomButton(
                  text: 'Save Profile & Submit for Verification',
                  isLoading: _isSaving,
                  onPressed: () => _handleSubmit(user.id),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DocumentUploadTile extends StatelessWidget {
  final String title;
  final String? fileName;
  final VoidCallback onPick;

  const _DocumentUploadTile({
    required this.title,
    required this.fileName,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        children: [
          const Icon(
            Icons.document_scanner_outlined,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.darkText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fileName ?? 'No file selected',
                  style: TextStyle(
                    color: fileName != null
                        ? AppColors.success
                        : AppColors.greyText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onPick,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cream,
              foregroundColor: AppColors.darkText,
              minimumSize: const Size(0, 44),
            ),
            child: const Text('Browse'),
          ),
        ],
      ),
    );
  }
}
