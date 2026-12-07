import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/admin_service.dart';
import '../../booking/data/booking_model.dart';
import '../../booking/data/service_model.dart';

final adminServiceProvider = Provider<AdminService>((ref) {
  return AdminService(Supabase.instance.client);
});

final adminMetricsProvider = FutureProvider<Map<String, int>>((ref) async {
  return ref.watch(adminServiceProvider).fetchAdminMetrics();
});

final adminBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  return ref.watch(adminServiceProvider).fetchAllBookings();
});

final adminCompanionsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  return ref.watch(adminServiceProvider).fetchAllCompanions();
});

final adminApprovedCompanionsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
      return ref.watch(adminServiceProvider).fetchApprovedCompanions();
    });

final adminServicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
  return ref.watch(adminServiceProvider).fetchAdminServices();
});

final adminUsersProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  return ref.watch(adminServiceProvider).fetchUsersList();
});

final adminReviewsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  return ref.watch(adminServiceProvider).fetchAllReviews();
});

final adminComplaintsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  return ref.watch(adminServiceProvider).fetchAllComplaints();
});

final adminAuditLogsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  return ref.watch(adminServiceProvider).fetchAuditLogs();
});
