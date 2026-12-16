enum NotificationType {
  eventDay,
  registrationDeadline,
}

class EventNotification {
  final String notificationId;
  final String eventId;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime sentAt;
  bool isRead;

  EventNotification({
    required this.notificationId,
    required this.eventId,
    required this.type,
    required this.title,
    required this.message,
    required this.sentAt,
    this.isRead = false,
  });

  // Convert Supabase records into notification objects.
  factory EventNotification.fromJson(
    Map<String, dynamic> json,
  ) {
    return EventNotification(
      notificationId: json['notification_id'] as String,
      eventId: json['event_id'] as String,

      type: json['notification_type'] == 'event_day'
          ? NotificationType.eventDay
          : NotificationType.registrationDeadline,

      title: json['title'] as String,
      message: json['message'] as String,

      sentAt: DateTime.parse(
        (json['sent_at'] ?? json['schedule_at']) as String,
      ).toLocal(),

      isRead: json['is_read'] as bool,
    );
  }
}
