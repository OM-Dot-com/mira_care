import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/booking/data/service_model.dart';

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

String imageUrlForService(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('social') ||
      lower.contains('outing') ||
      lower.contains('companion')) {
    return 'https://images.unsplash.com/photo-1516307365426-fea591f28e46?auto=format&fit=crop&w=600&q=80';
  }
  if (lower.contains('errand')) {
    return 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?auto=format&fit=crop&w=600&q=80';
  }
  if (lower.contains('home')) {
    return 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=600&q=80';
  }
  if (lower.contains('hospital')) {
    return 'https://images.unsplash.com/photo-1576765608535-5f04d1e3f289?auto=format&fit=crop&w=600&q=80';
  }
  if (lower.contains('tech')) {
    return 'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=600&q=80';
  }
  return 'https://images.unsplash.com/photo-1576765608535-5f04d1e3f289?auto=format&fit=crop&w=600&q=80';
}

String shortDescriptionForService(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('social') || lower.contains('outing')) {
    return 'For outings & recreation';
  }
  if (lower.contains('errand')) {
    return 'For appointments & tasks';
  }
  if (lower.contains('home')) {
    return 'For care & companionship';
  }
  if (lower.contains('hospital')) {
    return 'For hospital appointments';
  }
  if (lower.contains('tech')) {
    return 'For a connected life';
  }
  return 'Thoughtful everyday support';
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
    final imgUrl = imageUrlForService(service.name);
    final shortDesc = shortDescriptionForService(service.name);

    return InkWell(
      onTap: onBook,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image with Category Chip
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Image.network(
                    imgUrl,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 130,
                      color: AppColors.lavenderTint,
                      child: const Center(
                        child: Icon(
                          Icons.volunteer_activism,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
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
                ),
              ],
            ),
            // Title & Description + Explore link
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      color: AppColors.darkText,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shortDesc,
                    style: const TextStyle(
                      color: AppColors.greyText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Explore',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
