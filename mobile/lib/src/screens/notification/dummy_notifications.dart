import 'notification_model.dart';

final List<EventNotification> dummyNotifications = [
  EventNotification(
    notificationId: 'N001',
    eventId: 'E001',
    type: NotificationType.eventDay,
    title: 'Event Day Reminder',
    message:
        'Leadership Workshop is happening today at 10:00 AM.',
    sentAt: DateTime(2026, 12, 20, 8, 0),
  ),
  EventNotification(
    notificationId: 'N002',
    eventId: 'E002',
    type: NotificationType.registrationDeadline,
    title: 'Registration Deadline',
    message:
        'Today is the last day to register for Cultural Festival.',
    sentAt: DateTime(2026, 12, 21, 8, 0),
  ),
  EventNotification(
    notificationId: 'N003',
    eventId: 'E003',
    type: NotificationType.eventDay,
    title: 'Event Day Reminder',
    message:
        'Volunteer Programme is happening today at 8:00 AM.',
    sentAt: DateTime(2026, 12, 27, 7, 0),
    isRead: true,
  ),
];
