enum CalendarEventType {
  registered,
  bookmarked,
  deadline,
}

class CalendarEvent {
  final String eventId;
  final String eventName;
  final DateTime startAt;
  final DateTime endAt;
  final String venue;
  final CalendarEventType type;

  const CalendarEvent({
    required this.eventId,
    required this.eventName,
    required this.startAt,
    required this.endAt,
    required this.venue,
    required this.type,
  });

  // Convert Supabase event records into calendar objects.
  factory CalendarEvent.fromJson(
    Map<String, dynamic> json, {
    required CalendarEventType type,
  }) {
    final isDeadline = type == CalendarEventType.deadline;

    return CalendarEvent(
      eventId: json['event_id'] as String,
      eventName: json['event_name'] as String,

      startAt: DateTime.parse(
        json[isDeadline
            ? 'registration_deadline'
            : 'start_at'] as String,
      ).toLocal(),

      endAt: DateTime.parse(
        json[isDeadline
            ? 'registration_deadline'
            : 'end_at'] as String,
      ).toLocal(),

      venue: isDeadline
          ? ''
          : (json['venue'] as String? ?? 'Not specified'),

      type: type,
    );
  }
}
