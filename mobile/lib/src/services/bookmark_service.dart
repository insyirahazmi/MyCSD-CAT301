
import 'package:supabase_flutter/supabase_flutter.dart';

class BookmarkService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get _userId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Student is not logged in.');
    }

    return user.id;
  }

  // Save an event
  Future<void> addBookmark(String eventId) async {
    await _supabase.from('bookmark').upsert(
      {
        'user_id': _userId,
        'event_id': eventId,
      },
      onConflict: 'user_id,event_id',
      ignoreDuplicates: true,
    );
  }

  // Remove a saved event
  Future<void> removeBookmark(String eventId) async {
    await _supabase
        .from('bookmark')
        .delete()
        .eq('user_id', _userId)
        .eq('event_id', eventId);
  }

  // Check whether an event is bookmarked
  Future<bool> isBookmarked(String eventId) async {
    final result = await _supabase
        .from('bookmark')
        .select('bookmark_id')
        .eq('user_id', _userId)
        .eq('event_id', eventId)
        .maybeSingle();

    return result != null;
  }

  // Retrieve all bookmarked event IDs
  Future<Set<String>> getBookmarkedEventIds() async {
    final result = await _supabase
        .from('bookmark')
        .select('event_id')
        .eq('user_id', _userId);

    return result
        .map<String>((row) => row['event_id'] as String)
        .toSet();
  }

  // Toggle bookmark status
  Future<bool> toggleBookmark(String eventId) async {
    final bookmarked = await isBookmarked(eventId);

    if (bookmarked) {
      await removeBookmark(eventId);
      return false;
    }

    await addBookmark(eventId);
    return true;
  }
}
