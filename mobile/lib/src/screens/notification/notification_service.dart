import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Retrieve the currently logged-in student's ID.
  String? get currentUserId {
    return _supabase.auth.currentUser?.id;
  }

  // Retrieve all sent notifications.
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final userId = currentUserId;

    if (userId == null) {
      throw StateError('Student is not logged in.');
    }

    final response = await _supabase
        .from('notification')
        .select()
        .eq('user_id', userId)
        .eq('status', 'sent')
        .order('sent_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  // Mark one notification as read.
  Future<void> markAsRead(String notificationId) async {
    final userId = currentUserId;

    if (userId == null) {
      throw StateError('Student is not logged in.');
    }

    await _supabase
        .from('notification')
        .update({'is_read': true})
        .eq('notification_id', notificationId)
        .eq('user_id', userId)
        .eq('status', 'sent');
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead() async {
    final userId = currentUserId;

    if (userId == null) {
      throw StateError('Student is not logged in.');
    }

    await _supabase
        .from('notification')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('status', 'sent')
        .eq('is_read', false);
  }
}
