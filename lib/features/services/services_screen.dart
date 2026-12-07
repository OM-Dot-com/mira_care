import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../booking/providers/booking_provider.dart';

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);

    return AppScaffold(
      bannerText: 'Our Services • Non-Clinical Senior Care',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Non-Clinical Services',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Transparent hourly pricing with police-verified companions for your peace of mind.',
            style: TextStyle(color: AppColors.cream, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 24),

          servicesAsync.when(
            loading: () => const SizedBox(
              height: 250,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.secondary),
              ),
            ),
            error: (err, _) => SectionCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 44,
                  ),
                  const SizedBox(height: 12),
                  Text('Failed to load services: $err'),
                ],
              ),
            ),
            data: (services) {
              if (services.isEmpty) {
                return const SectionCard(
                  child: Text('No services available at the moment.'),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SectionCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.volunteer_activism,
                              color: AppColors.primary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service.name,
                                  style: const TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '₹${service.pricePerHour.toStringAsFixed(0)} / hour • Non-clinical',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (service.description != null &&
                                    service.description!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    service.description!,
                                    style: const TextStyle(
                                      color: AppColors.greyText,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => context.go(
                                    '/book?serviceId=${service.id}',
                                  ),
                                  child: const Text('Book This Service'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
