import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../companions/providers/companion_provider.dart';
import 'data/booking_model.dart';
import 'providers/booking_provider.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  ConsumerState<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> {
  bool _isBusy = false;

  Future<void> _handleCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Cancel Booking?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to cancel this companion visit?',
          style: TextStyle(color: AppColors.cream, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Keep Booking',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isBusy = true);
    try {
      await ref.read(bookingServiceProvider).cancelBooking(widget.bookingId);
      ref.invalidate(bookingDetailsProvider(widget.bookingId));
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking cancelled.'),
            backgroundColor: AppColors.secondary,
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
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleReschedule(BookingModel booking) async {
    DateTime newDate = booking.startTime.isBefore(DateTime.now())
        ? DateTime.now().add(const Duration(days: 1))
        : booking.startTime;
    TimeOfDay newTime = TimeOfDay.fromDateTime(booking.startTime);
    int hours = booking.durationInHours.round().clamp(1, 8);

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Text(
              'Reschedule Visit',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_today,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    DateFormat('EEE, d MMM yyyy').format(newDate),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: newDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) setDialogState(() => newDate = picked);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.access_time,
                    color: AppColors.secondary,
                  ),
                  title: Text(
                    newTime.format(ctx),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: newTime,
                    );
                    if (picked != null) setDialogState(() => newTime = picked);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: hours,
                  dropdownColor: Colors.white,
                  items: [1, 2, 3, 4, 5, 6, 8]
                      .map(
                        (h) =>
                            DropdownMenuItem(value: h, child: Text('$h hours')),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => hours = v);
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.cream),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save New Time'),
              ),
            ],
          );
        },
      ),
    );

    if (save != true) return;
    final start = DateTime(
      newDate.year,
      newDate.month,
      newDate.day,
      newTime.hour,
      newTime.minute,
    );
    final end = start.add(Duration(hours: hours));

    setState(() => _isBusy = true);
    try {
      await ref
          .read(bookingServiceProvider)
          .rescheduleBooking(
            bookingId: booking.id,
            startTime: start,
            endTime: end,
          );
      ref.invalidate(bookingDetailsProvider(widget.bookingId));
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking rescheduled successfully.'),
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
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingDetailsProvider(widget.bookingId));
    final visitUpdatesAsync = ref.watch(
      visitUpdatesStreamProvider(widget.bookingId),
    );
    final visitInfoAsync = ref.watch(visitInfoProvider(widget.bookingId));
    final hasReviewedAsync = ref.watch(
      hasReviewedBookingProvider(widget.bookingId),
    );

    return AppScaffold(
      bannerText: 'Booking Details • Visit Tracking',
      headerAction: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/bookings');
          }
        },
      ),
      body: bookingAsync.when(
        loading: () => const SizedBox(
          height: 350,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (err, stack) => SectionCard(
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 12),
              Text(
                'Failed to load booking details.\n$err',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.darkText),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(bookingDetailsProvider(widget.bookingId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (booking) {
          if (booking == null) {
            return SectionCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 56,
                    color: AppColors.greyText,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Booking Not Found',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/bookings'),
                    child: const Text('Back to My Bookings'),
                  ),
                ],
              ),
            );
          }

          final dateStr = DateFormat('EEEE, d MMMM yyyy')
              .format(booking.startTime);
          final startTimeStr = DateFormat('h:mm a').format(booking.startTime);
          final endTimeStr = DateFormat('h:mm a').format(booking.endTime);
          final companion = booking.companionProfile;
          final canModify =
              booking.status == 'requested' ||
              booking.status == 'confirmed' ||
              booking.status == 'assigned';
          final isCompleted = booking.status == 'completed';
          final alreadyReviewed = hasReviewedAsync.asData?.value ?? false;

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
                          booking.displayCode,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          booking.service,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 14),

              // Status Timeline Card
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Visit Status Progress',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (booking.visitStage != null)
                          StatusChip(status: booking.visitStage!),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _StatusTimeline(
                      currentStatus: booking.status,
                      visitStage: booking.visitStage,
                    ),
                    visitInfoAsync.when(
                      data: (visit) {
                        if (visit == null) return const SizedBox.shrink();
                        final checkIn = visit['check_in_at'] != null
                            ? DateFormat('h:mm a, d MMM').format(
                                DateTime.parse(visit['check_in_at']).toLocal(),
                              )
                            : null;
                        final checkOut = visit['check_out_at'] != null
                            ? DateFormat('h:mm a, d MMM').format(
                                DateTime.parse(visit['check_out_at']).toLocal(),
                              )
                            : null;

                        if (checkIn == null && checkOut == null) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (checkIn != null)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.login,
                                        color: AppColors.success,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Visit Started: $checkIn',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (checkOut != null) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.logout,
                                        color: AppColors.primary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Visit Completed: $checkOut',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Visit Information Card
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
                    _DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Date',
                      value: dateStr,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.access_time,
                      label: 'Time',
                      value:
                          '$startTimeStr - $endTimeStr (${booking.durationInHours.toStringAsFixed(1)} hours)',
                    ),
                    if (booking.seniorName != null &&
                        booking.seniorName!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.elderly_outlined,
                        label: 'Senior',
                        value:
                            '${booking.seniorName}${booking.seniorAge != null ? ' (${booking.seniorAge} yrs)' : ''}',
                      ),
                    ],
                    if (booking.address != null &&
                        booking.address!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        value: booking.address!,
                      ),
                    ],
                    if (booking.specialPreferences != null &&
                        booking.specialPreferences!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.accessibility_new,
                        label: 'Preferences',
                        value: booking.specialPreferences!,
                      ),
                    ],
                    if (booking.emergencyContact != null &&
                        booking.emergencyContact!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.emergency_outlined,
                        label: 'Emergency',
                        value: booking.emergencyContact!,
                      ),
                    ],
                    if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.note_outlined,
                        label: 'Notes',
                        value: booking.notes!,
                      ),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount:',
                          style: TextStyle(
                            color: AppColors.greyText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          booking.totalAmount != null
                              ? '₹${booking.totalAmount!.toStringAsFixed(0)}'
                              : 'Pending Quote',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    if (booking.paymentStatus == 'unpaid' &&
                        booking.status != 'cancelled') ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              context.go('/bookings/${widget.bookingId}/pay'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.darkText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          icon: const Icon(Icons.payment, size: 20),
                          label: Text(
                            'Pay Online Now (${booking.totalAmount != null ? '₹${booking.totalAmount!.toStringAsFixed(0)}' : ''})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Assigned Companion Card
              if (companion != null && booking.companionId != null)
                InkWell(
                  onTap: () =>
                      context.push('/companions/${booking.companionId}'),
                  borderRadius: BorderRadius.circular(24),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Assigned Companion (View Profile)',
                              style: TextStyle(
                                color: AppColors.darkText,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.primary),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                (companion['full_name'] as String? ?? 'C')[0]
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    companion['full_name'] as String? ??
                                        'Assigned Companion',
                                    style: const TextStyle(
                                      color: AppColors.darkText,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (companion['rating_avg'] != null) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: AppColors.secondary,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${companion['rating_avg']} (${companion['rating_count'] ?? 0} reviews)',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else if (booking.status != 'cancelled')
                const SectionCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.hourglass_empty,
                        color: AppColors.secondary,
                        size: 32,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Companion Assignment Pending\nOur team is matching a verified companion for your visit.',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Live Visit Updates Feed
              const Text(
                'Visit Updates',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              visitUpdatesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                error: (_, _) => const Text(
                  'Could not load updates.',
                  style: TextStyle(color: AppColors.cream),
                ),
                data: (updates) {
                  if (updates.isEmpty) {
                    return const SectionCard(
                      child: Column(
                        children: [
                          Icon(
                            Icons.speaker_notes_outlined,
                            color: AppColors.greyText,
                            size: 40,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No visit updates posted yet',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Status milestones and companion notes will appear here during the visit.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.greyText,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: updates.map((update) {
                      final message = update['message'] as String? ?? '';
                      final photoPath = update['photo_path'] as String?;
                      final createdAt = update['created_at'] != null
                          ? DateFormat('h:mm a, d MMM').format(
                              DateTime.parse(update['created_at']).toLocal(),
                            )
                          : '';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Companion Update',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    createdAt,
                                    style: const TextStyle(
                                      color: AppColors.greyText,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                message,
                                style: const TextStyle(
                                  color: AppColors.darkText,
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                              if (photoPath != null &&
                                  photoPath.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                FutureBuilder<String?>(
                                  future: ref
                                      .read(companionServiceProvider)
                                      .getSignedVisitPhotoUrl(photoPath),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const SizedBox(
                                        height: 120,
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      );
                                    }
                                    if (snapshot.hasData &&
                                        snapshot.data != null) {
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.network(
                                          snapshot.data!,
                                          height: 220,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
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

              const SizedBox(height: 24),

              if (booking.paymentStatus == 'unpaid' &&
                  booking.status != 'cancelled') ...[
                CustomButton(
                  text:
                      'Pay Online Now (${booking.totalAmount != null ? '₹${booking.totalAmount!.toStringAsFixed(0)}' : ''})',
                  icon: Icons.payment,
                  backgroundColor: AppColors.secondary,
                  textColor: AppColors.darkText,
                  onPressed: () =>
                      context.go('/bookings/${widget.bookingId}/pay'),
                ),
                const SizedBox(height: 14),
              ],

              if (isCompleted && booking.companionId != null) ...[
                alreadyReviewed
                    ? const SectionCard(
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: AppColors.success),
                            SizedBox(width: 10),
                            Text(
                              'You have already submitted a review for this visit.',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : CustomButton(
                        text: 'Leave Visit Review',
                        icon: Icons.star_outline,
                        backgroundColor: AppColors.secondary,
                        textColor: AppColors.darkText,
                        onPressed: () => context.go(
                          '/bookings/${widget.bookingId}/review?service=${Uri.encodeComponent(booking.service)}',
                        ),
                      ),
                const SizedBox(height: 14),
              ],

              if (canModify) ...[
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: _isBusy
                              ? null
                              : () => _handleReschedule(booking),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.secondary),
                          ),
                          icon: const Icon(Icons.schedule),
                          label: const Text('Reschedule'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'Cancel',
                        height: 56,
                        backgroundColor: AppColors.error,
                        textColor: Colors.white,
                        isLoading: _isBusy,
                        onPressed: _handleCancel,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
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
          width: 90,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: AppColors.greyText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.darkText,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final String currentStatus;
  final String? visitStage;

  const _StatusTimeline({required this.currentStatus, this.visitStage});

  @override
  Widget build(BuildContext context) {
    const steps = [
      {'key': 'requested', 'label': 'Pending / Requested'},
      {'key': 'confirmed', 'label': 'Confirmed'},
      {'key': 'assigned', 'label': 'Companion Assigned'},
      {'key': 'in_progress', 'label': 'Visit In Progress'},
      {'key': 'completed', 'label': 'Completed'},
    ];

    if (currentStatus == 'cancelled') {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel, color: AppColors.error),
            SizedBox(width: 10),
            Text(
              'This booking has been cancelled.',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    int currentStepIndex = steps.indexWhere((s) => s['key'] == currentStatus);
    if (currentStepIndex < 0) currentStepIndex = 0;

    return Column(
      children: List.generate(steps.length, (index) {
        final isPassed = index <= currentStepIndex;
        final isCurrent = index == currentStepIndex;
        final isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isPassed ? AppColors.secondary : AppColors.cream,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isPassed ? AppColors.darkText : AppColors.greyText,
                      width: 2,
                    ),
                  ),
                  child: isPassed
                      ? const Icon(
                          Icons.check,
                          size: 14,
                          color: AppColors.darkText,
                        )
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 26,
                    color: index < currentStepIndex
                        ? AppColors.secondary
                        : AppColors.cream,
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  steps[index]['label']!,
                  style: TextStyle(
                    color: isCurrent
                        ? AppColors.primary
                        : (isPassed ? AppColors.darkText : AppColors.greyText),
                    fontSize: 16,
                    fontWeight: isCurrent
                        ? FontWeight.w800
                        : (isPassed ? FontWeight.w700 : FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
