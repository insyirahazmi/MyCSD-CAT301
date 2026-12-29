import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../notification/notification_page.dart';
import 'conflict_detector.dart';
import '../notification/push_notification_service.dart';

import '../../theme/app_theme.dart';
import 'calendar_event.dart';
import 'dummy_events.dart';
import 'calendar_service.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  final CalendarService _calendarService =
      CalendarService();

  List<CalendarEvent> _calendarEvents = [];

  bool _isLoading = true;
  bool _isDemoMode = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCalendarEvents();
  }

  Future<void> _loadCalendarEvents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _calendarEvents = [];
    });

    try {
      final userId = _calendarService.currentUserId;

      // Use dummy data when no student is logged in.
      if (userId == null) {
        if (!mounted) return;

        setState(() {
          _isDemoMode = true;
          _calendarEvents =
              List<CalendarEvent>.from(dummyEvents);
          _isLoading = false;
        });

        return;
      }

// Retrieve actual registered and bookmarked events.
final events = await _calendarService
    .getCalendarEvents();

      if (!mounted) return;

      setState(() {
        _isDemoMode = false;
        _calendarEvents = events;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Calendar loading error: $error');

      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load calendar events.';
        _isLoading = false;
      });
    }
  }


// Retrieve events for a selected date.
List<CalendarEvent> _getEventsForDay(DateTime day) {
  return _calendarEvents.where((event) {
    return isSameDay(event.startAt, day);
  }).toList();
}

  // Determine the colour of each event type.
  Color _getEventColor(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.registered:
        return AppColors.greenTint;
      case CalendarEventType.bookmarked:
        return AppColors.blue;
      case CalendarEventType.deadline:
        return AppColors.yellow;
    }
  }

  // Determine the label of each event type.
  String _getEventLabel(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.registered:
        return 'Registered';
      case CalendarEventType.bookmarked:
        return 'Bookmarked';
      case CalendarEventType.deadline:
        return 'Registration Deadline';
    }
  }

  // Determine the icon of each event type.
  IconData _getEventIcon(CalendarEventType type) {
    switch (type) {
      case CalendarEventType.registered:
        return Icons.check_circle_outline;
      case CalendarEventType.bookmarked:
        return Icons.bookmark_outline;
      case CalendarEventType.deadline:
        return Icons.access_time;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'My Calendar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [

          IconButton(
  icon: const Icon(Icons.notifications_active_outlined),
  tooltip: 'Enable push notifications',
  onPressed: () async {
    try {
      final token =
          await PushNotificationService().initialize();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            token != null
                ? 'Push notifications enabled!'
                : 'Notification permission not granted or token unavailable.',
          ),
        ),
      );
    } catch (error) {
      debugPrint('Push notification error: $error');

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to enable push notifications.',
          ),
        ),
      );
    }
  },
),
          
          IconButton(
  icon: const Icon(Icons.refresh),
  tooltip: 'Refresh calendar',
  onPressed: _isLoading ? null : _loadCalendarEvents,
),

          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const NotificationPage(),
              ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Plan your campus activities',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Keep track of your events and deadlines.',
              style: TextStyle(
                color: AppColors.muted,
              ),
            ),

            const SizedBox(height: 20),

              // Loading indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: LinearProgressIndicator(
                  color: AppColors.green,
                ),
              ),

            // Error message
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Text(_errorMessage!),
                    TextButton(
                      onPressed: _loadCalendarEvents,
                     child: const Text('Try again'),
                    ),
                 ],
                ),
              ),

              // Demo mode indicator
              if (_isDemoMode && !_isLoading && _errorMessage == null)
              const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Demo mode - displaying sample events',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ),

            // Calendar section
            Container(

              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),

              child: TableCalendar<CalendarEvent>(
                firstDay: DateTime(2020, 1, 1),
                lastDay: DateTime(2100, 12, 31),
                focusedDay: _focusedDay,

                calendarFormat: CalendarFormat.month,
                startingDayOfWeek: StartingDayOfWeek.monday,

                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },

                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },

                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },

                eventLoader: _getEventsForDay,

                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),

                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),

                  todayDecoration: BoxDecoration(
                    color: AppColors.greenTint,
                    shape: BoxShape.circle,
                  ),

                  todayTextStyle: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.bold,
                  ),

                  outsideDaysVisible: false,
                ),

                calendarBuilders:
                    CalendarBuilders<CalendarEvent>(
                  markerBuilder: (context, day, events) {
                    if (events.isEmpty) {
                      return null;
                    }

                    return Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: events.take(4).map((event) {
                        return Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: _getEventColor(event.type),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.muted,
                              width: 0.5,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Calendar legend
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _buildLegend(
                  AppColors.greenTint,
                  'Registered',
                ),
                _buildLegend(
                  AppColors.blue,
                  'Bookmarked',
                ),
                _buildLegend(
                  AppColors.yellow,
                  'Deadline',
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Selected date
            Text(
              DateFormat('EEEE, d MMMM yyyy')
                  .format(_selectedDay),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),

            const SizedBox(height: 12),

            // Display events for the selected date
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.green,
                ),
              )
            else if (_errorMessage != null)
              const SizedBox.shrink()
            else if (selectedEvents.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.greenTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.event_available,
                      size: 40,
                      color: AppColors.green,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No activities scheduled',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Select another date to view events.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...selectedEvents.map(_buildEventCard),
          ],
        ),
      ),
    );
  }

  // Build a calendar legend item.
  Widget _buildLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.muted,
              width: 0.5,
            ),
          ),
        ),

        const SizedBox(width: 6),

        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  // Build an individual event card.
  Widget _buildEventCard(CalendarEvent event) {
    final isDeadline =
        event.type == CalendarEventType.deadline;

    final conflicts = ConflictDetector.findConflicts(
      event,
      _calendarEvents,
    );

    final hasConflict = conflicts.isNotEmpty;

    final timeText = isDeadline
        ? 'Register before '
            '${DateFormat('h:mm a').format(event.startAt)}'
        : '${DateFormat('h:mm a').format(event.startAt)}'
            ' - '
            '${DateFormat('h:mm a').format(event.endAt)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _getEventColor(event.type),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            _getEventIcon(event.type),
            color: AppColors.ink,
            size: 28,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  _getEventLabel(event.type),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  event.eventName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(timeText),

if (!isDeadline)
  Text(event.venue),

if (hasConflict) ...[
  const SizedBox(height: 12),

  Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.pink,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 20,
              color: AppColors.ink,
            ),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Schedule Conflict',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        ...conflicts.map(
          (otherEvent) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Overlaps with ${otherEvent.eventName}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
      ],
    ),
  ),
],

              ],
            ),
          ),
        ],
      ),
    );
  }
}
