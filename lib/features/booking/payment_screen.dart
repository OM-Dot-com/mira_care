import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../../widgets/status_chip.dart';
import 'providers/booking_provider.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const PaymentScreen({super.key, required this.bookingId});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _selectedMethod = 'Razorpay Demo • UPI';
  final _refController = TextEditingController();
  bool _isProcessing = false;
  bool _demoCompleted = false;
  String? _errorMessage;

  final List<String> _methods = [
    'Razorpay Demo • UPI',
    'Razorpay Demo • Card',
    'Razorpay Demo • Net Banking',
  ];

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  Future<void> _handleDemoCheckout() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(bookingServiceProvider)
          .payForBooking(
            bookingId: widget.bookingId,
            method: _selectedMethod,
            reference: _refController.text.trim().isNotEmpty
                ? _refController.text.trim()
                : 'DEMO-${DateTime.now().millisecondsSinceEpoch}',
          );

      ref.invalidate(bookingDetailsProvider(widget.bookingId));
      ref.invalidate(myBookingsProvider);
      ref.invalidate(paymentHistoryProvider);

      if (mounted) {
        setState(() => _demoCompleted = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingDetailsProvider(widget.bookingId));

    return AppScaffold(
      bannerText: 'Payment Summary • Demo Mode (Razorpay Prep)',
      maxContentWidth: 680,
      headerAction: IconButton(
        icon: const Icon(Icons.close, color: AppColors.darkText),
        onPressed: () => context.go('/bookings/${widget.bookingId}'),
      ),
      body: bookingAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(color: AppColors.secondary),
          ),
        ),
        error: (e, _) => SectionCard(child: Text('Error loading booking: $e')),
        data: (booking) {
          if (booking == null) {
            return const SectionCard(child: Text('Booking not found.'));
          }

          final amount = booking.totalAmount ?? 0.0;

          if (_demoCompleted || booking.paymentStatus == 'paid') {
            return SectionCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                    size: 68,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Demo Payment Recorded',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Booking ${booking.displayCode} (₹${amount.toStringAsFixed(0)}) is marked as recorded in Demo Mode. Live Razorpay settlement requires production merchant keys on the backend.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.greyText,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    text: 'Back to Booking Details',
                    onPressed: () =>
                        context.go('/bookings/${widget.bookingId}'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => context.go('/payments'),
                    child: const Text('View Payment History'),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payment Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),

              // Explicit Demo Mode Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.secondary, width: 2),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.science_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'DEMO MODE — Razorpay Production Gateway Pending: Live online payment credentials are not configured. No real money is charged here; submitting records a demo checkout entry.',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Price Breakdown',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const StatusChip(status: 'demo'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Booking ID:',
                          style: TextStyle(color: AppColors.greyText),
                        ),
                        Text(
                          booking.displayCode,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Service:',
                          style: TextStyle(color: AppColors.greyText),
                        ),
                        Text(
                          booking.service,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Duration:',
                          style: TextStyle(color: AppColors.greyText),
                        ),
                        Text(
                          '${booking.durationInHours.toStringAsFixed(1)} hrs',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Estimate:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Demo Method',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._methods.map((method) {
                      final isSelected = _selectedMethod == method;
                      return InkWell(
                        onTap: () => setState(() => _selectedMethod = method),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 12,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withValues(alpha: 0.08)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.cream,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.greyText,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                method,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _refController,
                label: 'Demo Reference Note (Optional)',
                hintText: 'Optional test note',
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                SectionCard(
                  backgroundColor: AppColors.error.withValues(alpha: 0.12),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              CustomButton(
                text: 'Record Demo Checkout (₹${amount.toStringAsFixed(0)})',
                isLoading: _isProcessing,
                onPressed: _handleDemoCheckout,
              ),
            ],
          );
        },
      ),
    );
  }
}
