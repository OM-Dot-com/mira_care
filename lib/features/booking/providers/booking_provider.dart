import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/auth_service.dart';
import '../../../services/booking_service.dart';
import '../data/booking_model.dart';
import '../data/service_model.dart';

final bookingServiceProvider = Provider<BookingService>((ref) {
  return BookingService(Supabase.instance.client);
});

final servicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
  final service = ref.watch(bookingServiceProvider);
  return service.fetchServices();
});

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final service = ref.watch(bookingServiceProvider);
  return service.fetchMyBookings();
});

final bookingDetailsProvider = FutureProvider.family<BookingModel?, String>((
  ref,
  bookingId,
) async {
  final service = ref.watch(bookingServiceProvider);
  return service.fetchBookingDetails(bookingId);
});

final visitUpdatesStreamProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, bookingId) {
      return Supabase.instance.client
          .from('visit_updates')
          .stream(primaryKey: ['id'])
          .eq('booking_id', bookingId)
          .order('created_at', ascending: false)
          .map((data) => List<Map<String, dynamic>>.from(data));
    });

final visitInfoProvider = FutureProvider.family<Map<String, dynamic>?, String>((
  ref,
  bookingId,
) async {
  try {
    final response = await Supabase.instance.client
        .from('visits')
        .select()
        .eq('booking_id', bookingId)
        .maybeSingle();
    return response;
  } catch (_) {
    return null;
  }
});

final hasReviewedBookingProvider = FutureProvider.family<bool, String>((
  ref,
  bookingId,
) async {
  return ref.watch(bookingServiceProvider).hasReviewedBooking(bookingId);
});

final paymentHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.watch(bookingServiceProvider).fetchPaymentHistory();
});
