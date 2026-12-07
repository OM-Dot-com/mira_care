import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/booking/data/service_model.dart';
import 'section_card.dart';

IconData iconForServiceName(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('hospital')) return Icons.local_hospital_outlined;
  if (lower.contains('home')) return Icons.home_outlined;
  if (lower.contains('social') || lower.contains('outing')) {
    return Icons.park_outlined;
  }
  if (lower.contains('errand')) return Icons.shopping_bag_outlined;
  if (lower.contains('tech')) return Icons.devices_outlined;
  return Icons.volunteer_activism_outlined;
}

class ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onBook;
  final bool isSelected;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onBook,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      backgroundColor: isSelected ? AppColors.cream : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  iconForServiceName(service.name),
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${service.pricePerHour.toStringAsFixed(0)} / hour • Non-clinical',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (service.description != null &&
              service.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              service.description!,
              style: const TextStyle(
                color: AppColors.greyText,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.darkText,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(Icons.calendar_month, size: 18),
              label: const Text(
                'Book This Service',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
