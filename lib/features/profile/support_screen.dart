import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/family_profile_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(familyProfileServiceProvider)
          .submitComplaint(
            subject: _subjectController.text,
            description: _descController.text,
          );
      _subjectController.clear();
      _descController.clear();
      ref.invalidate(myComplaintsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Support ticket submitted. Our team will respond shortly.',
            ),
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
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(currentUserProvider) != null;
    final complaintsAsync = ref.watch(myComplaintsProvider);

    return AppScaffold(
      bannerText: 'Help & Support • Mitra Care',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Help, Support & Trust',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Frequently asked questions, safety policies, companion verification details, and support tickets.',
            style: TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 20),

          // Non-clinical Scope Notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.secondary, width: 1.5),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.medical_services_outlined, color: AppColors.error),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.nonClinicalNote,
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Contact Placeholders
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Contact Information (Placeholders)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 10),
                Text('Phone: ${AppConstants.supportPhonePlaceholder}'),
                SizedBox(height: 4),
                Text('Email: ${AppConstants.supportEmailPlaceholder}'),
                SizedBox(height: 4),
                Text('Office: ${AppConstants.officeAddressPlaceholder}'),
                SizedBox(height: 4),
                Text('Hours: ${AppConstants.supportHoursPlaceholder}'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // FAQs & Policies
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Frequently Asked Questions & Policies',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                const ExpansionTile(
                  title: Text(
                    'How are companions verified?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Every companion submits government ID proof, police verification documentation, and a profile photograph into a private encrypted bucket. Only administrators can approve companions after manual review.',
                      ),
                    ),
                  ],
                ),
                const ExpansionTile(
                  title: Text(
                    'What services are NOT included?',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Mitra Care provides non-clinical companionship only. Companions do not provide clinical nursing, medical treatment, emergency medical care, cooking, or housekeeping.',
                      ),
                    ),
                  ],
                ),
                const ExpansionTile(
                  title: Text(
                    'Booking Cancellation Policy (Placeholder)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        '[Cancellation Policy Placeholder: Families can cancel or reschedule pending/confirmed/assigned bookings prior to visit start. Final refund windows and fee rules will be published before commercial launch.]',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.push('/safety'),
                      child: const Text('Safety Guidelines'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push('/privacy'),
                      child: const Text('Privacy Policy'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.push('/terms'),
                      child: const Text('Terms & Conditions'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (isLoggedIn) ...[
            const SizedBox(height: 24),
            const Text(
              'Raise a Complaint or Support Ticket',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _subjectController,
                    label: 'Subject',
                    hintText: 'Brief summary of your issue',
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Subject is required'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: _descController,
                    label: 'Description',
                    hintText: 'Describe your question or concern in detail...',
                    maxLines: 4,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  CustomButton(
                    text: 'Submit Support Ticket',
                    isLoading: _submitting,
                    onPressed: _submitTicket,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'My Support Tickets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            complaintsAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => SectionCard(child: Text('Error: $e')),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return const SectionCard(
                    child: Text('No support tickets filed.'),
                  );
                }
                return Column(
                  children: tickets.map((t) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    t.subject,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                StatusChip(status: t.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(t.description),
                            if (t.adminNotes != null &&
                                t.adminNotes!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Admin Response: ${t.adminNotes!}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
