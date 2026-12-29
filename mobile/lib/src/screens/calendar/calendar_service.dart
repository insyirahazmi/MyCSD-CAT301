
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

  // Retrieve student registrations from Supabase.
  Future<List<Map<String, dynamic>>> getRegisteredEvents() async {
    final userId = currentUserId;

    if (userId == null) {
      throw StateError('Student is not logged in.');
    }

    final response = await _supabase
        .from('event_registration')
        .select('''
          registration_id,
          registration_status,
          event_id,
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

  // Check whether the registration is confirmed.
  bool _isConfirmed(Map<String, dynamic> registration) {
    final status = registration['registration_status']
        .toString()
        .trim()
        .toLowerCase();

    return status == 'confirmed';
  }

  // Check whether the student has an active registration.
  bool _hasActiveRegistration(Map<String, dynamic> registration) {
    final status = registration['registration_status']
        .toString()
        .trim()
        .toLowerCase();

    return status == 'confirmed' ||
        status == 'pending' ||
        status == 'waitlisted';
  }

  // Check whether the event is available.
  bool _isAvailableEvent(Map<String, dynamic> event) {
    final status = event['event_status']
        .toString()
        .trim()
        .toLowerCase();

    return status == 'approved';
  }

  // Convert confirmed registrations into calendar entries.
  Future<List<CalendarEvent>> getRegisteredCalendarEvents() async {
    final registrations = await getRegisteredEvents();

    final List<CalendarEvent> calendarEvents = [];

    for (final registration in registrations) {
      if (!_isConfirmed(registration)) continue;

      final event = registration['event'];

      if (event == null) continue;

      final eventData = Map<String, dynamic>.from(event as Map);

      if (!_isAvailableEvent(eventData)) continue;

      calendarEvents.add(
        CalendarEvent.fromJson(
          eventData,
          type: CalendarEventType.registered,
        ),
      );
    }

    return calendarEvents;
  }

  // Convert bookmarked records into calendar entries.
  Future<List<CalendarEvent>> getBookmarkedCalendarEvents({
    Set<String> registeredEventIds = const {},
    Set<String> activeRegistrationEventIds = const {},
  }) async {
    final bookmarks = await getBookmarkedEvents();

    final List<CalendarEvent> calendarEvents = [];

    for (final bookmark in bookmarks) {
      final event = bookmark['event'];

      if (event == null) continue;

      final eventData = Map<String, dynamic>.from(event as Map);

      if (!_isAvailableEvent(eventData)) continue;

      final eventId = eventData['event_id'].toString();

      // Skip events that are already confirmed registrations.
      if (registeredEventIds.contains(eventId)) continue;

      // Add the bookmarked event.
      calendarEvents.add(
        CalendarEvent.fromJson(
          eventData,
          type: CalendarEventType.bookmarked,
        ),
      );

      final requiresRegistration =
          eventData['registration_required'] == true;

      final deadline = eventData['registration_deadline'];

      // Add a deadline only if the student has not registered.
      if (requiresRegistration &&
          deadline != null &&
          !activeRegistrationEventIds.contains(eventId)) {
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

  // Combine registered and bookmarked calendar events.
  Future<List<CalendarEvent>> getCalendarEvents() async {
    final registrations = await getRegisteredEvents();

    final List<CalendarEvent> registeredEvents = [];

    final Set<String> registeredEventIds = {};
    final Set<String> activeRegistrationEventIds = {};

    for (final registration in registrations) {
      final eventId = registration['event_id'].toString();

      if (_hasActiveRegistration(registration)) {
        activeRegistrationEventIds.add(eventId);
      }

      if (!_isConfirmed(registration)) continue;

      final event = registration['event'];

      if (event == null) continue;

      final eventData = Map<String, dynamic>.from(event as Map);

      if (!_isAvailableEvent(eventData)) continue;

      registeredEventIds.add(eventId);

      registeredEvents.add(
        CalendarEvent.fromJson(
          eventData,
          type: CalendarEventType.registered,
        ),
      );
    }

    final bookmarkedEvents = await getBookmarkedCalendarEvents(
      registeredEventIds: registeredEventIds,
      activeRegistrationEventIds: activeRegistrationEventIds,
    );

    final allEvents = [
      ...registeredEvents,
      ...bookmarkedEvents,
    ];

    // Sort calendar entries by date and time.
    allEvents.sort(
      (a, b) => a.startAt.compareTo(b.startAt),
    );

    return allEvents;
  }
}