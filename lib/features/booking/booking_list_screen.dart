import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import 'providers/booking_provider.dart';

class BookingListScreen extends ConsumerStatefulWidget {
  const BookingListScreen({super.key});

  @override
  ConsumerState<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends ConsumerState<BookingListScreen> {
  int _selectedTab = 0; // 0: Upcoming, 1: Active, 2: Past

  Future<void> _refresh() async {
    ref.invalidate(myBookingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    return AppScaffold(
      bannerText: 'My Bookings • DNM Care Visits',
      headerAction: IconButton(
        icon: Icon(Icons.refresh, color: headingColor),
        tooltip: 'Refresh bookings',
        onPressed: _refresh,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'My Bookings',
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => context.go('/book'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.darkText,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Book New',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Track active, upcoming, and past companionship visits.',
            style: TextStyle(color: subtitleColor, fontSize: 15),
          ),
          const SizedBox(height: 20),

          // Custom Tab Header
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.cream,
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                _TabButton(
                  label: 'Upcoming',
                  selected: _selectedTab == 0,
                  isDark: isDark,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                _TabButton(
                  label: 'Active',
                  selected: _selectedTab == 1,
                  isDark: isDark,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
                _TabButton(
                  label: 'Past Visits',
                  selected: _selectedTab == 2,
                  isDark: isDark,
                  onTap: () => setState(() => _selectedTab = 2),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          bookingsAsync.when(
            loading: () => const SizedBox(
              height: 300,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              ),
            ),
            error: (err, stack) => SectionCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load bookings.\n$err',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: headingColor),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (bookings) {
              final upcoming = bookings
                  .where(
                    (b) =>
                        b.status == 'requested' ||
                        b.status == 'confirmed' ||
                        b.status == 'assigned',
                  )
                  .toList();
              final active = bookings
                  .where((b) => b.status == 'in_progress')
                  .toList();
              final past = bookings
                  .where(
                    (b) => b.status == 'completed' || b.status == 'cancelled',
                  )
                  .toList();

              List currentList = upcoming;
              if (_selectedTab == 1) currentList = active;
              if (_selectedTab == 2) currentList = past;

              if (currentList.isEmpty) {
                return SectionCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_note_outlined,
                          size: 56,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _selectedTab == 0
                              ? 'No upcoming visits scheduled'
                              : (_selectedTab == 1
                                  ? 'No active visits right now'
                                  : 'No past visit records'),
                          style: TextStyle(
                            color: headingColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Book a verified companion to assist your loved ones.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: currentList.length,
                itemBuilder: (context, index) {
                  final booking = currentList[index];
                  final dateStr = DateFormat(
                    'EEE, d MMM yyyy',
                  ).format(booking.startTime);
                  final startTimeStr = DateFormat(
                    'h:mm a',
                  ).format(booking.startTime);
                  final endTimeStr = DateFormat(
                    'h:mm a',
                  ).format(booking.endTime);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: () => context.go('/bookings/${booking.id}'),
                      borderRadius: BorderRadius.circular(24),
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        booking.displayCode,
                                        style: const TextStyle(
                                          color: AppColors.secondary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        booking.service,
                                        style: TextStyle(
                                          color: headingColor,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusChip(status: booking.status),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: subtitleColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    color: subtitleColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: subtitleColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$startTimeStr - $endTimeStr (${booking.durationInHours.toStringAsFixed(1)} hrs)',
                                  style: TextStyle(
                                    color: subtitleColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            if (booking.address != null &&
                                booking.address!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: subtitleColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      booking.address!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: subtitleColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  booking.totalAmount != null
                                      ? '₹${booking.totalAmount!.toStringAsFixed(0)}'
                                      : 'Price pending',
                                  style: TextStyle(
                                    color: headingColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Row(
                                  children: [
                                    Text(
                                      'View Details',
                                      style: TextStyle(
                                        color: AppColors.secondary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right,
                                      color: AppColors.secondary,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : (isDark ? AppColors.darkSecondaryText : AppColors.greyText),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
