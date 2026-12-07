import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textCol;

    switch (status.toLowerCase()) {
      case 'approved':
      case 'confirmed':
      case 'completed':
      case 'visit_completed':
      case 'paid':
      case 'active':
      case 'resolved':
      case 'accepted':
        bg = AppColors.success.withValues(alpha: 0.15);
        textCol = AppColors.success;
        break;
      case 'pending':
      case 'requested':
      case 'unpaid':
      case 'in_progress':
      case 'on_the_way':
      case 'arrived':
      case 'visit_started':
      case 'in_review':
      case 'open':
      case 'demo':
        bg = AppColors.secondary.withValues(alpha: 0.22);
        textCol = AppColors.darkText;
        break;
      case 'rejected':
      case 'cancelled':
      case 'suspended':
      case 'inactive':
      case 'dismissed':
        bg = AppColors.error.withValues(alpha: 0.15);
        textCol = AppColors.error;
        break;
      case 'assigned':
      case 'refunded':
      case 'admin':
      case 'companion':
      case 'family':
        bg = AppColors.primary.withValues(alpha: 0.14);
        textCol = AppColors.primary;
        break;
      default:
        bg = AppColors.cream;
        textCol = AppColors.darkText;
    }

    final displayLabel = status.replaceAll('_', ' ').toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayLabel,
        style: TextStyle(
          color: textCol,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
