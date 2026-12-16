import 'package:supabase_flutter/supabase_flutter.dart';
import 'calendar_event.dart';

class CalendarService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Retrieve the currently logged-in student's ID.
  String? get currentUserId {
    return _supabase.auth.currentUser?.id;
  }

  // Retrieve bookmarked events from Supabase.
  Future<List<Map<String, dynamic>>> getBookmarkedEvents() async {
    final userId = currentUserId;

    if (userId == null) {
      throw StateError('Student is not logged in.');
    }

    final response = await _supabase
        .from('bookmark')
        .select('''
          bookmark_id,
          bookmarked_at,
          event:event_id (
            event_id,
            event_name,
            venue,
            start_at,
            end_at,
            registration_required,
            registration_deadline,
            event_status
          )
        ''')
        .eq('user_id', userId);

    return List<Map<String, dynamic>>.from(response);
  }

  // Convert bookmarked records into calendar entries.
  Future<List<CalendarEvent>> getBookmarkedCalendarEvents() async {
    final bookmarks = await getBookmarkedEvents();

    final List<CalendarEvent> calendarEvents = [];

    for (final bookmark in bookmarks) {
      final event = bookmark['event'];

      if (event == null) continue;

      final eventData = Map<String, dynamic>.from(event as Map);

      // Add the actual bookmarked event.
      calendarEvents.add(
        CalendarEvent.fromJson(
          eventData,
          type: CalendarEventType.bookmarked,
        ),
      );

      // Check whether the event requires registration.
      final requiresRegistration =
          eventData['registration_required'] == true;

      final deadline = eventData['registration_deadline'];

      // Add a registration deadline entry if available.
      if (requiresRegistration && deadline != null) {
        calendarEvents.add(
          CalendarEvent.fromJson(
            eventData,
            type: CalendarEventType.deadline,
          ),
        );
      }
    }

    return calendarEvents;
  }
}
