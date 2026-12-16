import 'calendar_event.dart';

final List<CalendarEvent> dummyEvents = [
  CalendarEvent(
    eventId: 'E001',
    eventName: 'Leadership Workshop',
    startAt: DateTime(2026, 12, 20, 10, 0),
    endAt: DateTime(2026, 12, 20, 12, 0),
    venue: 'Dewan Kuliah A',
    type: CalendarEventType.registered,
  ),

  CalendarEvent(
    eventId: 'E002',
    eventName: 'Cultural Festival',
    startAt: DateTime(2026, 12, 23, 9, 0),
    endAt: DateTime(2026, 12, 23, 12, 0),
    venue: 'Dewan Tuanku Syed Putra',
    type: CalendarEventType.bookmarked,
  ),

  CalendarEvent(
    eventId: 'E002',
    eventName: 'Cultural Festival',
    startAt: DateTime(2026, 12, 21, 23, 59),
    endAt: DateTime(2026, 12, 21, 23, 59),
    venue: '',
    type: CalendarEventType.deadline,
  ),

  CalendarEvent(
    eventId: 'E003',
    eventName: 'Volunteer Programme',
    startAt: DateTime(2026, 12, 27, 8, 0),
    endAt: DateTime(2026, 12, 27, 13, 0),
    venue: 'USM Main Campus',
    type: CalendarEventType.registered,
  ),

  CalendarEvent(
  eventId: 'E004',
  eventName: 'Career Talk',
  startAt: DateTime(2026, 12, 20, 11, 0),
  endAt: DateTime(2026, 12, 20, 13, 0),
  venue: 'Dewan Kuliah B',
  type: CalendarEventType.bookmarked,
  ),
];
