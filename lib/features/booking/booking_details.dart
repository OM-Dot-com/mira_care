import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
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

  Future<void> _handleCancel(BookingModel booking) async {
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
          'Are you sure you want to cancel this companion visit request?',
          style: TextStyle(color: AppColors.cream, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'No, Keep Booking',
              style: TextStyle(color: AppColors.cream),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(
              'Yes, Cancel Request',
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
            content: Text('Booking request cancelled.'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _handleReschedule(BookingModel booking) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: booking.startTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (selectedDate == null || !mounted) return;

    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(booking.startTime),
    );

    if (selectedTime == null || !mounted) return;

    final newStart = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    final duration = booking.endTime.difference(booking.startTime);
    final newEnd = newStart.add(duration);

    setState(() => _isBusy = true);
    try {
      await ref.read(bookingServiceProvider).rescheduleBooking(
            bookingId: widget.bookingId,
            startTime: newStart,
            endTime: newEnd,
          );
      ref.invalidate(bookingDetailsProvider(widget.bookingId));
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Booking rescheduled successfully! Status updated to requested for re-confirmation.',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    final alreadyReviewed = hasReviewedAsync.asData?.value ?? false;

    return AppScaffold(
      bannerText: 'Booking Details • Visit Tracking',
      headerAction: IconButton(
        icon: Icon(Icons.arrow_back, color: headingColor),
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
                style: TextStyle(color: headingColor),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(
                  bookingDetailsProvider(widget.bookingId),
                ),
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
                  Text(
                    'Booking Not Found',
                    style: TextStyle(
                      color: headingColor,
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

          final dateStr = DateFormat(
            'EEEE, d MMMM yyyy',
          ).format(booking.startTime);
          final startTimeStr = DateFormat('h:mm a').format(booking.startTime);
          final endTimeStr = DateFormat('h:mm a').format(booking.endTime);
          final companion = booking.companionProfile;
          final canModify =
              booking.status == 'requested' || booking.status == 'confirmed';
          final isCompleted = booking.status == 'completed';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking.service,
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 12),

              if (booking.status == 'cancelled') ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.cancel_outlined,
                        color: AppColors.error,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This booking has been cancelled.',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Status Timeline Card
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Visit Status Progress',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _StatusTimeline(currentStatus: booking.status),

                    // Check-in / Check-out timestamps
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
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.cream,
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
                                        'Checked In: $checkIn',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: headingColor,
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
                                        'Checked Out: $checkOut',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: headingColor,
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
                      error: (err, st) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Trust Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.cream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.secondary),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pay after plan confirmation • Police-verified non-clinical companion guarantee.',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
                    Text(
                      'Visit Information',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Date',
                      value: dateStr,
                      textColor: headingColor,
                      subtitleColor: subtitleColor,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.access_time,
                      label: 'Time',
                      value:
                          '$startTimeStr - $endTimeStr (${booking.durationInHours.toStringAsFixed(1)} hours)',
                      textColor: headingColor,
                      subtitleColor: subtitleColor,
                    ),
                    if (booking.address != null &&
                        booking.address!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        value: booking.address!,
                        textColor: headingColor,
                        subtitleColor: subtitleColor,
                      ),
                    ],
                    if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.note_outlined,
                        label: 'Notes',
                        value: booking.notes!,
                        textColor: headingColor,
                        subtitleColor: subtitleColor,
                      ),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Amount:',
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          booking.totalAmount != null
                              ? '₹${booking.totalAmount!.toStringAsFixed(0)}'
                              : 'Pending Quote',
                          style: const TextStyle(
                            color: AppColors.secondary,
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
                          onPressed: () => context.go(
                            '/bookings/${widget.bookingId}/pay',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.darkText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          icon: const Icon(Icons.payment, size: 20),
                          label: Text(
                            booking.totalAmount != null
                                ? 'Pay Online Now (₹${booking.totalAmount!.toStringAsFixed(0)})'
                                : 'Pay Online Now',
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

              // Assigned Companion Card (Tappable to view full profile)
              if (companion != null && booking.companionId != null)
                InkWell(
                  onTap: () =>
                      context.push('/companions/${booking.companionId}'),
                  borderRadius: BorderRadius.circular(24),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Assigned Companion (View Profile)',
                              style: TextStyle(
                                color: headingColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.secondary,
                            ),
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
                                        'Verified Companion',
                                    style: TextStyle(
                                      color: headingColor,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${companion['city'] ?? 'Mumbai'} • ${companion['experience_years'] ?? 3}+ yrs exp',
                                    style: TextStyle(color: subtitleColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Live Visit Updates Feed
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Visit Updates',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    visitUpdatesAsync.when(
                      data: (updates) {
                        if (updates.isEmpty) {
                          return Text(
                            'No status updates posted yet for this visit.',
                            style: TextStyle(color: subtitleColor),
                          );
                        }
                        return Column(
                          children: updates.map((u) {
                            final timeStr = DateFormat('h:mm a').format(
                              DateTime.parse(u['created_at']).toLocal(),
                            );
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          u['update_text'] ?? '',
                                          style: TextStyle(
                                            color: headingColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          timeStr,
                                          style: TextStyle(
                                            color: subtitleColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, st) =>
                          Text('Could not load updates: $err'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons (Cancel / Reschedule / Review)
              if (canModify && !isCompleted && booking.status != 'cancelled')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isBusy ? null : () => _handleCancel(booking),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size(0, 50),
                        ),
                        child: const Text('Cancel Visit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _isBusy ? null : () => _handleReschedule(booking),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 50),
                        ),
                        child: const Text('Reschedule'),
                      ),
                    ),
                  ],
                ),

              if (isCompleted && !alreadyReviewed) ...[
                const SizedBox(height: 12),
                CustomButton(
                  text: 'Write a Review for Companion',
                  icon: Icons.star_rate,
                  onPressed: () => context.push(
                    '/bookings/${booking.id}/review',
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final String currentStatus;

  const _StatusTimeline({required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final stages = [
      'requested',
      'confirmed',
      'assigned',
      'in_progress',
      'completed',
    ];
    int currentIndex = stages.indexOf(currentStatus);
    if (currentStatus == 'cancelled') currentIndex = -1;

    final labels = [
      'Requested',
      'Confirmed',
      'Assigned',
      'In Progress',
      'Completed',
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(labels.length, (index) {
        final isDone = currentIndex >= index;
        final isCurrent = currentIndex == index;

        return Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppColors.success
                    : (isCurrent
                          ? AppColors.secondary
                          : Colors.grey.shade300),
              ),
              child: Icon(
                isDone ? Icons.check : Icons.circle,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              labels[index],
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDone || isCurrent
                    ? AppColors.darkText
                    : AppColors.greyText,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color textColor;
  final Color subtitleColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.textColor,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: subtitleColor, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
