import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/companion_service.dart';
import '../data/companion_model.dart';

final companionServiceProvider = Provider<CompanionService>((ref) {
  return CompanionService(Supabase.instance.client);
});

final approvedCompanionsProvider = FutureProvider<List<CompanionModel>>((
  ref,
) async {
  return ref.watch(companionServiceProvider).fetchApprovedCompanions();
});

final companionProfileProvider = FutureProvider.family<CompanionModel?, String>(
  (ref, companionId) async {
    final service = ref.watch(companionServiceProvider);
    return service.fetchCompanionProfile(companionId);
  },
);

final companionAvailabilityProvider =
    FutureProvider.family<List<AvailabilitySlotModel>, String>((
      ref,
      companionId,
    ) async {
      return ref
          .watch(companionServiceProvider)
          .fetchCompanionAvailability(companionId);
    });

final companionReviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, companionId) async {
      final service = ref.watch(companionServiceProvider);
      return service.fetchCompanionReviews(companionId);
    });
