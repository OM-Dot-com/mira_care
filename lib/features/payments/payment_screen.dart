import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import '../booking/providers/booking_provider.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(paymentHistoryProvider);

    return AppScaffold(
      bannerText: 'Payment History • Razorpay Preparation (Demo Mode)',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payments & Billing History',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'View recorded payment summaries and refund statuses. Live Razorpay gateway integration is pending production merchant setup.',
            style: TextStyle(color: AppColors.cream, fontSize: 15),
          ),
          const SizedBox(height: 20),
          historyAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
            error: (e, _) => SectionCard(child: Text('Error: $e')),
            data: (items) {
              if (items.isEmpty) {
                return SectionCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 56,
                        color: AppColors.greyText,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No payment records yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.go('/bookings'),
                        child: const Text('View My Bookings'),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: items.map((p) {
                  final booking = p['booking'] as Map? ?? {};
                  final service = booking['service'] as String? ?? 'Visit';
                  final bookingId = p['booking_id'] as String?;
                  final status = p['status'] as String? ?? 'paid';
                  final refundStatus = p['refund_status'] as String? ?? 'none';
                  final isDemo = p['is_demo'] as bool? ?? true;
                  final createdAt = p['created_at'] != null
                      ? DateFormat('d MMM yyyy, h:mm a')
                            .format(DateTime.parse(p['created_at']).toLocal())
                      : '';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: bookingId != null
                          ? () => context.go('/bookings/$bookingId')
                          : null,
                      borderRadius: BorderRadius.circular(24),
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    service,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    if (isDemo)
                                      const StatusChip(status: 'demo'),
                                    StatusChip(status: status),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Amount: ₹${p['amount']} • Method: ${p['method']}',
                            ),
                            if (refundStatus != 'none')
                              Text(
                                'Refund Status: ${refundStatus.toUpperCase()}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            if (createdAt.isNotEmpty)
                              Text(
                                createdAt,
                                style: const TextStyle(
                                  color: AppColors.greyText,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
