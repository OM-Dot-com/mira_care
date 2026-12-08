import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import '../../widgets/service_card.dart';
import 'providers/booking_provider.dart';

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark ? Colors.white : AppColors.darkText;
    final subtitleColor = isDark
        ? AppColors.darkSecondaryText
        : AppColors.greyText;

    return AppScaffold(
      bannerText: 'Services • Non-Clinical Senior Companionship',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Companionship Services',
            style: TextStyle(
              color: headingColor,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose a non-clinical support service tailored to your parent or elderly relative.',
            style: TextStyle(color: subtitleColor, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.secondary, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.nonClinicalNote,
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          servicesAsync.when(
            loading: () => const SizedBox(
              height: 240,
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
                  Text(
                    'Failed to load services.\n$err',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: headingColor),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(servicesProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (services) {
              if (services.isEmpty) {
                return SectionCard(
                  child: Text(
                    'No active services found right now.',
                    style: TextStyle(color: headingColor),
                  ),
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 840
                      ? 3
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const spacing = 16.0;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: services.map((s) {
                      return SizedBox(
                        width: cardWidth,
                        child: ServiceCard(
                          service: s,
                          onBook: () => context.go('/book?serviceId=${s.id}'),
                        ),
                      );
                    }).toList(),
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
