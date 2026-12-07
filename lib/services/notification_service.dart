import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

class NotificationService {
  final SupabaseClient _client;

  NotificationService(this._client);

  Stream<List<Map<String, dynamic>>> streamMyNotifications(String userId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((rows) => List<Map<String, dynamic>>.from(rows));
  }

  Future<void> markAsRead(String id) async {
    try {
      await _client.rpc('mark_notification_read', params: {'p_id': id});
    } catch (_) {
      await _client.from('notifications').update({'read': true}).eq('id', id);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _client.rpc('mark_all_notifications_read');
    } catch (_) {
      final uid = _client.auth.currentUser?.id;
      if (uid != null) {
        await _client
            .from('notifications')
            .update({'read': true})
            .eq('user_id', uid)
            .eq('read', false);
      }
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(Supabase.instance.client);
});

final notificationsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(notificationServiceProvider).streamMyNotifications(user.id);
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsStreamProvider).asData?.value ?? [];
  return list.where((n) => n['read'] != true).length;
});
