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

List<String> checklistForService(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('hospital')) {
    return ['Doctor consultation escort', 'Medication pickup & billing', 'Physical support & wheelchair help'];
  }
  if (lower.contains('home')) {
    return ['Warm conversation & reading', 'Engaging indoor activities', 'Companionship during tea & meals'];
  }
  if (lower.contains('social') || lower.contains('outing')) {
    return ['Park walks & temple visits', 'Family gatherings & events', 'Safe outdoor mobility'];
  }
  if (lower.contains('errand')) {
    return ['Grocery & pharmacy runs', 'Bank & post office visits', 'Prescription refilling'];
  }
  if (lower.contains('tech')) {
    return ['Smartphone & WhatsApp help', 'Video calls with family', 'TV & internet troubleshooting'];
  }
  return ['Personalized non-clinical care', 'Safe mobility support', 'Dedicated family updates'];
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
    final checklist = checklistForService(service.name);

    return SectionCard(
      backgroundColor: isSelected ? AppColors.lavenderTint : AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  iconForServiceName(service.name),
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.lavenderTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'NON-CLINICAL CARE',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.name,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${service.pricePerHour.toStringAsFixed(0)} / hour',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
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
          const SizedBox(height: 12),
          ...checklist.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.darkText,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: const Icon(Icons.calendar_month, size: 18),
              label: const Text(
                'Book / Reserve',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
