import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';
import 'providers/companion_provider.dart';

class CompanionProfileScreen extends ConsumerWidget {
  final String companionId;

  const CompanionProfileScreen({super.key, required this.companionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(companionProfileProvider(companionId));
    final reviewsAsync = ref.watch(companionReviewsProvider(companionId));
    final availabilityAsync = ref.watch(
      companionAvailabilityProvider(companionId),
    );

    return AppScaffold(
      bannerText: 'Verified Companion Profile • Mitra Care',
      headerAction: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/companions');
          }
        },
      ),
      body: profileAsync.when(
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
                'Failed to load companion profile.\n$err',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.darkText),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(companionProfileProvider(companionId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (companion) {
          if (companion == null) {
            return const SectionCard(
              child: Column(
                children: [
                  Icon(
                    Icons.person_off_outlined,
                    size: 56,
                    color: AppColors.greyText,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Companion Profile Not Found',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          final isApproved = companion.verificationStatus == 'approved';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionCard(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.primary,
                      backgroundImage:
                          companion.avatarUrl != null &&
                              companion.avatarUrl!.isNotEmpty
                          ? NetworkImage(companion.avatarUrl!)
                          : null,
                      child:
                          companion.avatarUrl == null ||
                              companion.avatarUrl!.isEmpty
                          ? Text(
                              companion.fullName.isNotEmpty
                                  ? companion.fullName[0].toUpperCase()
                                  : 'C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      companion.fullName,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isApproved
                                    ? AppColors.success
                                    : AppColors.secondary)
                                .withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isApproved ? Icons.verified : Icons.hourglass_top,
                            color: isApproved
                                ? AppColors.success
                                : AppColors.darkText,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isApproved
                                ? 'ADMIN-VERIFIED COMPANION'
                                : 'VERIFICATION ${companion.verificationStatus.toUpperCase()}',
                            style: TextStyle(
                              color: isApproved
                                  ? AppColors.success
                                  : AppColors.darkText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${companion.ratingAvg.toStringAsFixed(1)} (${companion.ratingCount} reviews)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.task_alt,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${companion.completedVisitsCount} completed visits',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.work_history_outlined,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${companion.experienceYears} yrs experience',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (companion.city != null &&
                        companion.city!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Service Area: ${companion.city!}',
                            style: const TextStyle(
                              color: AppColors.greyText,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (isApproved && companion.available) ...[
                      const SizedBox(height: 18),
                      CustomButton(
                        text: 'Book This Companion',
                        onPressed: () =>
                            context.go('/book?companionId=${companion.userId}'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (companion.bio != null && companion.bio!.isNotEmpty) ...[
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About Companion',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        companion.bio!,
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (companion.serviceCategories.isNotEmpty) ...[
                      const Text(
                        'Service Categories',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: companion.serviceCategories.map((cat) {
                          return Chip(
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.1,
                            ),
                            side: BorderSide.none,
                            label: Text(
                              cat,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (companion.skills.isNotEmpty) ...[
                      const Text(
                        'Skills & Assistance',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: companion.skills.map((skill) {
                          return Chip(
                            backgroundColor: AppColors.cream,
                            side: BorderSide.none,
                            label: Text(
                              skill,
                              style: const TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (companion.languages.isNotEmpty) ...[
                      const Text(
                        'Languages Spoken',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: companion.languages.map((lang) {
                          return Chip(
                            backgroundColor: AppColors.secondary.withValues(
                              alpha: 0.2,
                            ),
                            side: BorderSide.none,
                            label: Text(
                              lang,
                              style: const TextStyle(
                                color: AppColors.darkText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Availability',
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    availabilityAsync.when(
                      loading: () => const Text('Loading schedule...'),
                      error: (_, _) => const Text('Schedule unavailable'),
                      data: (slots) {
                        if (slots.isEmpty) {
                          return Text(
                            companion.available
                                ? 'Available on request during daytime slots.'
                                : 'Currently paused for new bookings.',
                            style: const TextStyle(color: AppColors.greyText),
                          );
                        }
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: slots.map((slot) {
                            return Chip(
                              backgroundColor: AppColors.cream,
                              side: BorderSide.none,
                              label: Text(
                                '${slot.dayLabel}: ${slot.shortRange}',
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Family Feedback & Reviews',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              reviewsAsync.when(
                loading: () => const SizedBox(
                  height: 120,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                error: (err, stack) => const Text(
                  'Could not load reviews.',
                  style: TextStyle(color: AppColors.cream),
                ),
                data: (reviews) {
                  if (reviews.isEmpty) {
                    return const SectionCard(
                      child: Column(
                        children: [
                          Icon(
                            Icons.rate_review_outlined,
                            color: AppColors.greyText,
                            size: 40,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No reviews yet',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Reviews from families appear after completed visits.',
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
                    children: reviews.map((review) {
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
                                  Text(
                                    review.reviewerName ?? 'Family Member',
                                    style: const TextStyle(
                                      color: AppColors.darkText,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: List.generate(5, (starIdx) {
                                      return Icon(
                                        starIdx < review.rating
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: AppColors.secondary,
                                        size: 18,
                                      );
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('d MMM yyyy')
                                    .format(review.createdAt),
                                style: const TextStyle(
                                  color: AppColors.greyText,
                                  fontSize: 13,
                                ),
                              ),
                              if (review.comment != null &&
                                  review.comment!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  review.comment!,
                                  style: const TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 15,
                                    height: 1.4,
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
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
