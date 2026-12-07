import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/providers/booking_provider.dart';
import 'companion_home_screen.dart';
import 'companion_onboarding_screen.dart';

class ShiftDetailsScreen extends ConsumerStatefulWidget {
  final String shiftId;

  const ShiftDetailsScreen({super.key, required this.shiftId});

  @override
  ConsumerState<ShiftDetailsScreen> createState() => _ShiftDetailsScreenState();
}

class _ShiftDetailsScreenState extends ConsumerState<ShiftDetailsScreen> {
  final _checkoutNotesController = TextEditingController();
  final _updateMessageController = TextEditingController();

  bool _isProcessing = false;
  PlatformFile? _updatePhotoFile;
  String? _updatePhotoName;

  @override
  void dispose() {
    _checkoutNotesController.dispose();
    _updateMessageController.dispose();
    super.dispose();
  }

  Future<void> _launchMaps(String address) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _respond(bool accept) async {
    setState(() => _isProcessing = true);
    try {
      await ref
          .read(companionAppServiceProvider)
          .respondToBooking(bookingId: widget.shiftId, accept: accept);
      ref.invalidate(bookingDetailsProvider(widget.shiftId));
      ref.invalidate(companionShiftsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept ? 'Shift accepted!' : 'Shift declined.'),
            backgroundColor: accept ? AppColors.success : AppColors.secondary,
          ),
        );
        if (!accept) context.go('/companion/dashboard');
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
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _updateStage(String stage, {String? note}) async {
    setState(() => _isProcessing = true);
    try {
      await ref
          .read(companionAppServiceProvider)
          .updateVisitStage(
            bookingId: widget.shiftId,
            stage: stage,
            note: note,
          );
      ref.invalidate(bookingDetailsProvider(widget.shiftId));
      ref.invalidate(companionShiftsProvider);
      ref.invalidate(visitUpdatesStreamProvider(widget.shiftId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Visit status updated to ${stage.replaceAll('_', ' ').toUpperCase()}.',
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
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _pickUpdatePhoto() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );
      if (res != null && res.files.single.bytes != null) {
        setState(() {
          _updatePhotoFile = res.files.single;
          _updatePhotoName = res.files.single.name;
        });
      }
    } catch (_) {}
  }

  Future<void> _handlePostUpdate() async {
    if (_updateMessageController.text.trim().isEmpty) return;

    setState(() => _isProcessing = true);
    try {
      await ref
          .read(companionAppServiceProvider)
          .postVisitUpdate(
            bookingId: widget.shiftId,
            message: _updateMessageController.text,
            photoBytes: _updatePhotoFile?.bytes,
          );
      _updateMessageController.clear();
      setState(() {
        _updatePhotoFile = null;
        _updatePhotoName = null;
      });
      ref.invalidate(visitUpdatesStreamProvider(widget.shiftId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visit update posted to family!'),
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
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shiftAsync = ref.watch(bookingDetailsProvider(widget.shiftId));
    final visitUpdatesAsync = ref.watch(
      visitUpdatesStreamProvider(widget.shiftId),
    );

    return AppScaffold(
      bannerText: 'Shift Details • Companion Portal',
      headerAction: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
        onPressed: () => context.go('/companion/dashboard'),
      ),
      body: shiftAsync.when(
        loading: () => const SizedBox(
          height: 350,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (e, _) => SectionCard(child: Text('Error: $e')),
        data: (shift) {
          if (shift == null) {
            return const SectionCard(child: Text('Shift not found.'));
          }

          final dateStr = DateFormat('EEEE, d MMMM yyyy')
              .format(shift.startTime);
          final startTimeStr = DateFormat('h:mm a').format(shift.startTime);
          final endTimeStr = DateFormat('h:mm a').format(shift.endTime);

          // Family details only exposed when authorized (confirmed / in_progress / completed)
          final bool canSeeFamilyContact =
              shift.status == 'confirmed' ||
              shift.status == 'in_progress' ||
              shift.status == 'completed';
          final familyProfile = shift.familyProfile;
          final familyName =
              familyProfile?['full_name'] as String? ?? 'Family Member';
          String? familyPhone;
          if (canSeeFamilyContact && familyProfile != null) {
            familyPhone = familyProfile['phone'] as String?;
          }

          final isPendingResponse = shift.status == 'assigned';
          final isConfirmed = shift.status == 'confirmed';
          final isInProgress = shift.status == 'in_progress';
          final isCompleted = shift.status == 'completed';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shift.displayCode,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          shift.service,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: shift.visitStage ?? shift.status),
                ],
              ),
              const SizedBox(height: 16),

              // Shift Info Card
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Visit Information',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.person_outline,
                      label: 'Family',
                      value: familyName,
                    ),
                    if (familyPhone != null) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'Family Phone',
                        value: familyPhone,
                      ),
                    ],
                    if (shift.seniorName != null) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.elderly_outlined,
                        label: 'Senior',
                        value:
                            '${shift.seniorName}${shift.seniorAge != null ? ' (${shift.seniorAge} yrs)' : ''}',
                      ),
                    ],
                    if (canSeeFamilyContact && shift.seniorPhone != null) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.call_outlined,
                        label: 'Senior Phone',
                        value: shift.seniorPhone!,
                      ),
                    ],
                    if (canSeeFamilyContact &&
                        shift.emergencyContact != null) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.emergency_outlined,
                        label: 'Emergency',
                        value: shift.emergencyContact!,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.calendar_today,
                      label: 'Date',
                      value: dateStr,
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: '$startTimeStr - $endTimeStr',
                    ),
                    if (shift.address != null && shift.address!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value: shift.address!,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchMaps(shift.address!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.navigation),
                          label: const Text('Open Address in Maps'),
                        ),
                      ),
                    ],
                    if (shift.specialPreferences != null &&
                        shift.specialPreferences!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.accessibility_new,
                        label: 'Preferences',
                        value: shift.specialPreferences!,
                      ),
                    ],
                    if (shift.notes != null && shift.notes!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.notes,
                        label: 'Notes',
                        value: shift.notes!,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (isPendingResponse)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Respond to Booking Request',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Accepting unlocks authorized family contact details and visit status controls.',
                        style: TextStyle(color: AppColors.greyText),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Accept Visit',
                              backgroundColor: AppColors.success,
                              textColor: Colors.white,
                              isLoading: _isProcessing,
                              onPressed: () => _respond(true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              text: 'Decline',
                              backgroundColor: AppColors.error,
                              textColor: Colors.white,
                              isLoading: _isProcessing,
                              onPressed: () => _respond(false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              if (isConfirmed || isInProgress)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Update Visit Progress',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (isConfirmed)
                            ElevatedButton(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _updateStage('on_the_way'),
                              child: const Text('On the Way'),
                            ),
                          if (isConfirmed)
                            ElevatedButton(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _updateStage('arrived'),
                              child: const Text('Arrived'),
                            ),
                          if (isConfirmed)
                            ElevatedButton(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _updateStage('visit_started'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Visit Started'),
                            ),
                        ],
                      ),
                      if (isInProgress) ...[
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _checkoutNotesController,
                          label: 'Visit Completion Summary / Notes',
                          hintText: 'Summarize activities, mood, and safe handover...',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 14),
                        CustomButton(
                          text: 'Mark Visit Completed',
                          backgroundColor: AppColors.secondary,
                          textColor: AppColors.darkText,
                          isLoading: _isProcessing,
                          onPressed: () => _updateStage(
                            'visit_completed',
                            note: _checkoutNotesController.text,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              if (isCompleted)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This visit has been completed.',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              if (isInProgress || isCompleted) ...[
                const Text(
                  'Post Visit Update for Family',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        controller: _updateMessageController,
                        label: 'Update Message',
                        hintText: 'e.g. Safely reached the clinic and waiting for consultation...',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _updatePhotoName ?? 'No photo attached',
                              style: TextStyle(
                                color: _updatePhotoName != null
                                    ? AppColors.success
                                    : AppColors.greyText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _pickUpdatePhoto,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.cream,
                              foregroundColor: AppColors.darkText,
                              minimumSize: const Size(0, 44),
                            ),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Add Photo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        text: 'Post Update',
                        backgroundColor: AppColors.primary,
                        textColor: Colors.white,
                        isLoading: _isProcessing,
                        onPressed: _handlePostUpdate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const Text(
                'Posted Visit Updates',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              visitUpdatesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.secondary),
                ),
                error: (_, _) => const Text(
                  'Error loading updates',
                  style: TextStyle(color: Colors.white),
                ),
                data: (updates) {
                  if (updates.isEmpty) {
                    return const Text(
                      'No updates posted yet.',
                      style: TextStyle(color: AppColors.cream),
                    );
                  }
                  return Column(
                    children: updates.map((u) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SectionCard(
                          child: Text(u['message'] as String? ?? ''),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        SizedBox(
          width: 105,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: AppColors.greyText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.darkText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
