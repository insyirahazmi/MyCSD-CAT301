import 'calendar_event.dart';

class ConflictDetector {
  static bool hasConflict(
    CalendarEvent first,
    CalendarEvent second,
  ) {
    // Ignore registration deadlines.
    if (first.type == CalendarEventType.deadline ||
        second.type == CalendarEventType.deadline) {
      return false;
    }

    // Ignore the same event.
    if (first.eventId == second.eventId) {
      return false;
    }

    // Check whether the event times overlap.
    return first.startAt.isBefore(second.endAt) &&
        first.endAt.isAfter(second.startAt);
  }

  static List<CalendarEvent> findConflicts(
    CalendarEvent event,
    List<CalendarEvent> allEvents,
  ) {
    return allEvents.where((otherEvent) {
      return hasConflict(event, otherEvent);
    }).toList();
  }
}