import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/booking/data/booking_model.dart';
import '../features/companions/data/companion_model.dart';

class CompanionAppService {
  final SupabaseClient _client;

  CompanionAppService(this._client);

  Future<Map<String, dynamic>?> fetchCompanionDetails(String userId) async {
    try {
      final res = await _client
          .from('companions')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return res;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCompanionOnboarding({
    required String userId,
    required String bio,
    required String city,
    required List<String> languages,
    required List<String> skills,
    int experienceYears = 0,
    List<String> serviceCategories = const [],
    String? photoUrl,
  }) async {
    try {
      await _client.rpc(
        'companion_submit_application',
        params: {
          'p_bio': bio.trim(),
          'p_city': city.trim(),
          'p_languages': languages,
          'p_skills': skills,
          'p_experience_years': experienceYears,
          'p_service_categories': serviceCategories,
          'p_photo_url': photoUrl,
        },
      );
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST202') {
        await _client.from('companions').upsert({
          'user_id': userId,
          'bio': bio.trim(),
          'city': city.trim(),
          'languages': languages,
          'skills': skills,
        });
        return;
      }
      throw e.message;
    } catch (_) {
      throw 'Failed to save companion profile. Please try again.';
    }
  }

  Future<String> uploadProfilePhoto({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    if (fileBytes.length > 5 * 1024 * 1024) {
      throw 'Profile photo exceeds 5MB limit.';
    }
    final ext = fileName.split('.').last.toLowerCase();
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage
        .from('profile-images')
        .uploadBinary(
          path,
          fileBytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('profile-images').getPublicUrl(path);
  }

  Future<void> uploadCompanionDocument({
    required String userId,
    required String docType,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      if (fileBytes.length > 5 * 1024 * 1024) {
        throw 'File size exceeds 5MB limit.';
      }

      final ext = fileName.split('.').last.toLowerCase();
      final path =
          '$userId/${docType}_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _client.storage
          .from('companion-docs')
          .uploadBinary(path, fileBytes);

      await _client.from('companion_documents').insert({
        'companion_id': userId,
        'doc_type': docType,
        'storage_path': path,
        'status': 'submitted',
      });
    } on StorageException catch (e) {
      throw e.message;
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyDocuments(String userId) async {
    try {
      final rows = await _client
          .from('companion_documents')
          .select()
          .eq('companion_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleOnlineAvailability(String userId, bool available) async {
    try {
      await _client
          .from('companions')
          .update({'available': available})
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update availability status.';
    }
  }

  Future<List<AvailabilitySlotModel>> fetchMyAvailability(String userId) async {
    try {
      final rows = await _client
          .from('companion_availability')
          .select()
          .eq('companion_id', userId)
          .order('day_of_week')
          .order('start_time');
      return (rows as List)
          .map((e) => AvailabilitySlotModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addAvailabilitySlot({
    required String userId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
  }) async {
    try {
      await _client.from('companion_availability').insert({
        'companion_id': userId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'is_available': true,
      });
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to add availability slot.';
    }
  }

  Future<void> deleteAvailabilitySlot(String id) async {
    await _client.from('companion_availability').delete().eq('id', id);
  }

  Future<List<BookingModel>> fetchAssignedShifts() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await _client
          .from('bookings')
          .select(
            '*, family_profile:profiles!bookings_family_id_fkey(full_name, phone)',
          )
          .eq('companion_id', user.id)
          .order('start_time', ascending: false);

      return (response as List)
          .map((item) => BookingModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to load assigned shifts.';
    }
  }

  Future<void> respondToBooking({
    required String bookingId,
    required bool accept,
    String? reason,
  }) async {
    try {
      await _client.rpc(
        'companion_respond_booking',
        params: {
          'p_booking_id': bookingId,
          'p_accept': accept,
          'p_reason': reason,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update booking response.';
    }
  }

  Future<void> updateVisitStage({
    required String bookingId,
    required String stage,
    String? note,
  }) async {
    try {
      await _client.rpc(
        'companion_update_visit_stage',
        params: {
          'p_booking_id': bookingId,
          'p_stage': stage,
          'p_note': note != null && note.trim().isNotEmpty ? note.trim() : null,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update visit stage.';
    }
  }

  Future<void> checkInShift(String bookingId) async {
    try {
      await _client.rpc(
        'companion_check_in',
        params: {'p_booking_id': bookingId},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to check in.';
    }
  }

  Future<void> checkOutShift(String bookingId, String notes) async {
    try {
      await _client.rpc(
        'companion_check_out',
        params: {
          'p_booking_id': bookingId,
          'p_notes': notes.trim().isNotEmpty ? notes.trim() : null,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to check out.';
    }
  }

  Future<void> postVisitUpdate({
    required String bookingId,
    required String message,
    Uint8List? photoBytes,
  }) async {
    try {
      String? photoPath;
      final user = _client.auth.currentUser;

      if (photoBytes != null && user != null) {
        if (photoBytes.length > 10 * 1024 * 1024) {
          throw 'Photo size exceeds 10MB limit.';
        }
        photoPath =
            '${user.id}/update_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _client.storage
            .from('visit-photos')
            .uploadBinary(photoPath, photoBytes);
      }

      await _client.rpc(
        'companion_post_update',
        params: {
          'p_booking_id': bookingId,
          'p_message': message.trim(),
          'p_photo_path': photoPath,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw e.toString();
    }
  }
}
