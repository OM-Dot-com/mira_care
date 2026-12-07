import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/booking/data/booking_model.dart';
import '../features/booking/data/service_model.dart';

class AdminService {
  final SupabaseClient _client;

  AdminService(this._client);

  Future<Map<String, int>> fetchAdminMetrics() async {
    try {
      final profiles = await _client.from('profiles').select('id, role');
      final companions = await _client
          .from('companions')
          .select('user_id, verification_status');
      final bookings = await _client.from('bookings').select('id, status');

      final pList = profiles as List;
      final cList = companions as List;
      final bList = bookings as List;

      return {
        'total_users': pList.length,
        'total_families': pList.where((p) => p['role'] == 'family').length,
        'total_companions': cList.length,
        'pending_companions': cList
            .where((c) => c['verification_status'] == 'pending')
            .length,
        'approved_companions': cList
            .where((c) => c['verification_status'] == 'approved')
            .length,
        'total_bookings': bList.length,
        'active_bookings': bList
            .where(
              (b) =>
                  b['status'] == 'requested' ||
                  b['status'] == 'confirmed' ||
                  b['status'] == 'assigned' ||
                  b['status'] == 'in_progress',
            )
            .length,
        'completed_bookings': bList
            .where((b) => b['status'] == 'completed')
            .length,
        'cancelled_bookings': bList
            .where((b) => b['status'] == 'cancelled')
            .length,
      };
    } catch (_) {
      return {
        'total_users': 0,
        'total_families': 0,
        'total_companions': 0,
        'pending_companions': 0,
        'approved_companions': 0,
        'total_bookings': 0,
        'active_bookings': 0,
        'completed_bookings': 0,
        'cancelled_bookings': 0,
      };
    }
  }

  Future<List<BookingModel>> fetchAllBookings() async {
    try {
      final response = await _client
          .from('bookings')
          .select(
            '*, companion_profile:profiles!bookings_companion_id_fkey(full_name, phone), '
            'family_profile:profiles!bookings_family_id_fkey(full_name, phone)',
          )
          .order('start_time', ascending: false);

      return (response as List)
          .map((item) => BookingModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw 'Failed to load bookings.';
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllCompanions() async {
    try {
      final response = await _client
          .from('companions')
          .select(
            '*, profile:profiles!companions_user_id_fkey(full_name, phone)',
          )
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchApprovedCompanions() async {
    try {
      final response = await _client
          .from('companions')
          .select(
            '*, profile:profiles!companions_user_id_fkey(full_name, phone)',
          )
          .eq('verification_status', 'approved');

      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchCompanionDocuments(
    String companionId,
  ) async {
    try {
      final response = await _client
          .from('companion_documents')
          .select()
          .eq('companion_id', companionId);

      final List<Map<String, dynamic>> docs = [];
      for (final doc in response as List) {
        final docMap = Map<String, dynamic>.from(doc as Map);
        final storagePath = docMap['storage_path'] as String?;
        if (storagePath != null) {
          try {
            final signedUrl = await _client.storage
                .from('companion-docs')
                .createSignedUrl(storagePath, 3600);
            docMap['signed_url'] = signedUrl;
          } catch (_) {}
        }
        docs.add(docMap);
      }
      return docs;
    } catch (_) {
      return [];
    }
  }

  Future<List<ServiceModel>> fetchAdminServices() async {
    try {
      final data = await _client.from('services').select().order('name');
      return (data as List)
          .map((item) => ServiceModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchUsersList() async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllReviews() async {
    try {
      final response = await _client
          .from('reviews')
          .select(
            '*, '
            'family_profile:profiles!reviews_family_id_fkey(full_name), '
            'companion_profile:profiles!reviews_companion_id_fkey(full_name)',
          )
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchAllComplaints() async {
    try {
      final response = await _client
          .from('complaints')
          .select(
            '*, reporter:profiles!complaints_user_id_fkey(full_name, phone)',
          )
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchAuditLogs() async {
    try {
      final response = await _client
          .from('audit_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(50);
      return List<Map<String, dynamic>>.from(response);
    } catch (_) {
      return [];
    }
  }

  Future<void> adminSetCompanionStatus(
    String companionId,
    String status,
  ) async {
    try {
      await _client.rpc(
        'admin_set_companion_status',
        params: {'p_companion_id': companionId, 'p_status': status},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update companion status.';
    }
  }

  Future<void> adminAssignCompanion(
    String bookingId,
    String companionId,
  ) async {
    try {
      await _client.rpc(
        'admin_assign_companion',
        params: {'p_booking_id': bookingId, 'p_companion_id': companionId},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to assign companion.';
    }
  }

  Future<void> adminSetBookingStatus(String bookingId, String status) async {
    try {
      await _client.rpc(
        'admin_set_booking_status',
        params: {'p_booking_id': bookingId, 'p_status': status},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update booking status.';
    }
  }

  Future<void> adminMarkPaid(
    String bookingId,
    String method,
    String reference,
  ) async {
    try {
      await _client.rpc(
        'admin_mark_paid',
        params: {
          'p_booking_id': bookingId,
          'p_method': method,
          'p_reference': reference.trim().isNotEmpty ? reference.trim() : null,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to mark payment as paid.';
    }
  }

  Future<void> adminUpdateService(
    String serviceId,
    double pricePerHour,
    bool active,
  ) async {
    try {
      await _client.rpc(
        'admin_update_service',
        params: {
          'p_id': serviceId,
          'p_price_per_hour': pricePerHour,
          'p_active': active,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update service pricing.';
    }
  }

  Future<void> adminToggleUserSuspension(String userId, bool suspended) async {
    try {
      await _client.rpc(
        'admin_toggle_user_suspension',
        params: {'p_user_id': userId, 'p_suspended': suspended},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update user suspension status.';
    }
  }

  Future<void> adminModerateReview(String reviewId, bool hidden) async {
    try {
      await _client.rpc(
        'admin_moderate_review',
        params: {'p_review_id': reviewId, 'p_hidden': hidden},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to moderate review.';
    }
  }

  Future<void> adminUpdateComplaint({
    required String complaintId,
    required String status,
    String? adminNotes,
  }) async {
    try {
      await _client.rpc(
        'admin_update_complaint',
        params: {
          'p_complaint_id': complaintId,
          'p_status': status,
          'p_admin_notes': adminNotes,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to update complaint.';
    }
  }

  Future<void> adminSendNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    try {
      await _client.rpc(
        'admin_send_notification',
        params: {'p_user_id': userId, 'p_title': title, 'p_body': body},
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (_) {
      throw 'Failed to send notification.';
    }
  }
}
