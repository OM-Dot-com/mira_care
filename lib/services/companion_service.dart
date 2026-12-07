import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/companions/data/companion_model.dart';

class CompanionService {
  final SupabaseClient _client;

  CompanionService(this._client);

  Future<List<CompanionModel>> fetchApprovedCompanions() async {
    try {
      final data = await _client
          .from('companions')
          .select(
            '*, profile:profiles!companions_user_id_fkey(full_name, phone)',
          )
          .eq('verification_status', 'approved')
          .order('rating_avg', ascending: false);

      return (data as List)
          .map((item) => CompanionModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to load verified companions.';
    }
  }

  Future<CompanionModel?> fetchCompanionProfile(String companionId) async {
    try {
      final data = await _client
          .from('companions')
          .select(
            '*, profile:profiles!companions_user_id_fkey(full_name, phone)',
          )
          .eq('user_id', companionId)
          .maybeSingle();

      if (data == null) return null;
      return CompanionModel.fromMap(data);
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to load companion profile. Please try again.';
    }
  }

  Future<List<AvailabilitySlotModel>> fetchCompanionAvailability(
    String companionId,
  ) async {
    try {
      final data = await _client
          .from('companion_availability')
          .select()
          .eq('companion_id', companionId)
          .eq('is_available', true)
          .order('day_of_week')
          .order('start_time');

      return (data as List)
          .map(
            (item) =>
                AvailabilitySlotModel.fromMap(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ReviewModel>> fetchCompanionReviews(String companionId) async {
    try {
      final response = await _client
          .from('reviews')
          .select(
            '*, family_profile:profiles!reviews_family_id_fkey(full_name)',
          )
          .eq('companion_id', companionId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => ReviewModel.fromMap(item as Map<String, dynamic>))
          .where((r) => !r.isHidden)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> submitReview({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      await _client.rpc(
        'family_submit_review',
        params: {
          'p_booking_id': bookingId,
          'p_rating': rating,
          'p_comment': comment != null && comment.trim().isNotEmpty
              ? comment.trim()
              : null,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to submit review. Please try again.';
    }
  }

  Future<String?> getSignedVisitPhotoUrl(String photoPath) async {
    try {
      final url = await _client.storage
          .from('visit-photos')
          .createSignedUrl(photoPath, 3600);
      return url;
    } catch (_) {
      return null;
    }
  }
}
