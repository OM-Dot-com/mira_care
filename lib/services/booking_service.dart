import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/booking/data/booking_model.dart';
import '../features/booking/data/service_model.dart';

class BookingService {
  final SupabaseClient _client;

  BookingService(this._client);

  Future<List<ServiceModel>> fetchServices() async {
    try {
      final data = await _client
          .from('services')
          .select()
          .eq('active', true)
          .order('name');

      return (data as List)
          .map((item) => ServiceModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw 'Failed to load services. Please check your network connection.';
    }
  }

  Future<String> createBooking({
    required String serviceId,
    required DateTime startTime,
    required DateTime endTime,
    required String address,
    String? notes,
    String? seniorName,
    int? seniorAge,
    String? seniorPhone,
    String? specialPreferences,
    String? emergencyContact,
    String? companionId,
  }) async {
    try {
      final response = await _client.rpc(
        'create_booking',
        params: {
          'p_service_id': serviceId,
          'p_start_time': startTime.toUtc().toIso8601String(),
          'p_end_time': endTime.toUtc().toIso8601String(),
          'p_address': address.trim(),
          'p_notes': notes != null && notes.trim().isNotEmpty ? notes.trim() : null,
          'p_companion_id': companionId,
        },
      );
      return response.toString();
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to create booking. Please try again.';
    }
  }

  Future<void> rescheduleBooking({
    required String bookingId,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    try {
      await _client.from('bookings').update({
        'start_time': startTime.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
        'status': 'requested',
      }).eq('id', bookingId).eq('family_id', _client.auth.currentUser?.id ?? '');
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to reschedule booking. Please try again.';
    }
  }

  Future<List<BookingModel>> fetchMyBookings() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await _client
          .from('bookings')
          .select(
            '*, companion_profile:profiles!bookings_companion_id_fkey(full_name, phone)',
          )
          .eq('family_id', user.id)
          .order('start_time', ascending: false);

      final List<BookingModel> bookings = [];
      for (final item in response as List) {
        bookings.add(BookingModel.fromMap(item as Map<String, dynamic>));
      }
      return bookings;
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to load your bookings. Please try again.';
    }
  }

  Future<BookingModel?> fetchBookingDetails(String bookingId) async {
    try {
      final response = await _client
          .from('bookings')
          .select(
            '*, '
            'companion_profile:profiles!bookings_companion_id_fkey(full_name, phone), '
            'family_profile:profiles!bookings_family_id_fkey(full_name, phone)',
          )
          .eq('id', bookingId)
          .maybeSingle();

      if (response == null) return null;

      final bookingMap = Map<String, dynamic>.from(response);

      // Fetch extra companion info if companion is assigned
      final companionId = response['companion_id'] as String?;
      if (companionId != null) {
        try {
          final compData = await _client
              .from('companions')
              .select('bio, skills, city, languages, rating_avg, rating_count')
              .eq('user_id', companionId)
              .maybeSingle();

          if (compData != null) {
            final existingProfile = Map<String, dynamic>.from(
              bookingMap['companion_profile'] as Map? ?? {},
            );
            existingProfile.addAll(compData);
            bookingMap['companion_profile'] = existingProfile;
          }
        } catch (_) {
          // Non-fatal if extended companion info read fails
        }
      }

      return BookingModel.fromMap(bookingMap);
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to load booking details. Please try again.';
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _client.rpc(
        'family_cancel_booking',
        params: {
          'p_booking_id': bookingId,
        },
      );
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to cancel booking. Please try again.';
    }
  }

  Future<void> payForBooking({
    required String bookingId,
    required String method,
    String? reference,
  }) async {
    try {
      await _client.rpc('family_make_payment', params: {
        'p_booking_id': bookingId,
        'p_method': method,
        'p_reference': reference,
      });
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to process payment. Please try again.';
    }
  }

  Future<bool> hasReviewedBooking(String bookingId) async {
    try {
      final res = await _client
          .from('reviews')
          .select('id')
          .eq('booking_id', bookingId)
          .maybeSingle();
      return res != null;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchPaymentHistory() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];
    try {
      final res = await _client
          .from('payments')
          .select('*, booking:bookings!payments_booking_id_fkey(service, start_time)')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (_) {
      return [];
    }
  }
}
