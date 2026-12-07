import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/section_card.dart';
import '../companions/providers/companion_provider.dart';
import 'providers/booking_provider.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final String serviceName;

  const ReviewScreen({
    super.key,
    required this.bookingId,
    required this.serviceName,
  });

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _commentController = TextEditingController();
  int _selectedRating = 5;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() => _isSubmitting = true);

    try {
      await ref
          .read(companionServiceProvider)
          .submitReview(
            bookingId: widget.bookingId,
            rating: _selectedRating,
            comment: _commentController.text,
          );

      ref.invalidate(bookingDetailsProvider(widget.bookingId));
      ref.invalidate(myBookingsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you! Your feedback has been submitted.'),
            backgroundColor: AppColors.success,
          ),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/bookings/${widget.bookingId}');
        }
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
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: 'Rate Visit • Mitra Care Feedback',
      headerAction: IconButton(
        icon: const Icon(Icons.close, color: AppColors.darkText),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/bookings');
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave a Review',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How was the companion visit for "${widget.serviceName}"?',
            style: const TextStyle(color: AppColors.cream, fontSize: 16),
          ),
          const SizedBox(height: 28),

          SectionCard(
            child: Column(
              children: [
                const Text(
                  'Select Rating',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    return IconButton(
                      iconSize: 42,
                      icon: Icon(
                        starValue <= _selectedRating
                            ? Icons.star
                            : Icons.star_border,
                        color: AppColors.secondary,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedRating = starValue;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_selectedRating out of 5 stars',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          CustomTextField(
            controller: _commentController,
            label: 'Your Review / Comments (Optional)',
            hintText: 'Share your feedback about the companion, punctuality, and care provided...',
            maxLines: 4,
            prefixIcon: const Icon(
              Icons.comment_outlined,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 32),

          CustomButton(
            text: 'Submit Review',
            isLoading: _isSubmitting,
            onPressed: _handleSubmit,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
