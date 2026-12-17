import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'notification_service.dart';

import '../../theme/app_theme.dart';
import 'notification_model.dart';
import 'dummy_notifications.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() =>
      _NotificationPageState();
}

class _NotificationPageState
    extends State<NotificationPage> {

  bool _showUnreadOnly = false;
  bool _isLoading = true;
  bool _isDemoMode = false;
  String? _errorMessage;

  final NotificationService _notificationService =
    NotificationService();

  List<EventNotification> _notifications = [];

    @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = _notificationService.currentUserId;

      // Use dummy data when testing without login.
      if (userId == null) {
        if (!mounted) return;

        setState(() {
          _isDemoMode = true;
          _notifications = List<EventNotification>.from(
            dummyNotifications,
          );
          _isLoading = false;
        });

        return;
      }

      // Retrieve actual notifications from Supabase.
      final records =
          await _notificationService.getNotifications();

      if (!mounted) return;

      setState(() {
        _isDemoMode = false;

        _notifications = records
            .map((record) =>
                EventNotification.fromJson(record))
            .toList();

        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Notification loading error: $error');

      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load notifications.';
        _isLoading = false;
      });
    }
  }


  int get _unreadCount {
    return _notifications
        .where((item) => !item.isRead)
        .length;
  }

    Future<void> _markAllAsRead() async {
    try {
      if (!_isDemoMode) {
        await _notificationService.markAllAsRead();
      }

      if (!mounted) return;

      setState(() {
        for (final item in _notifications) {
          item.isRead = true;
        }
      });
    } catch (error) {
      debugPrint('Mark all as read error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notifications.'),
        ),
      );
    }
  }

    Future<void> _markAsRead(
    EventNotification item,
  ) async {
    if (item.isRead) return;

    try {
      if (!_isDemoMode) {
        await _notificationService.markAsRead(
          item.notificationId,
        );
      }

      if (!mounted) return;

      setState(() {
        item.isRead = true;
      });
    } catch (error) {
      debugPrint('Mark as read error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notification.'),
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {

    final visibleNotifications = _notifications
        .where((item) =>
            !_showUnreadOnly || !item.isRead)
        .toList()
      ..sort((a, b) =>
          b.sentAt.compareTo(a.sentAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            icon: const Icon(Icons.done_all),
            onPressed: _unreadCount == 0
                ? null
                : _markAllAsRead,
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay updated',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Never miss your campus activities.',
                  style: TextStyle(
                    color: AppColors.muted,
                  ),
                ),

                const SizedBox(height: 20),

                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: !_showUnreadOnly,
                      selectedColor:
                          AppColors.greenTint,
                      onSelected: (_) {
                        setState(() {
                          _showUnreadOnly = false;
                        });
                      },
                    ),

                    ChoiceChip(
                      label: Text(
                        'Unread ($_unreadCount)',
                      ),
                      selected: _showUnreadOnly,
                      selectedColor:
                          AppColors.greenTint,
                      onSelected: (_) {
                        setState(() {
                          _showUnreadOnly = true;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
            ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.green,
              ),
            )
            : _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 12),
                    Text(_errorMessage!),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _loadNotifications,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            : visibleNotifications.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    ),
                    itemCount: visibleNotifications.length,
                    itemBuilder: (context, index) {
                      return _buildNotificationCard(
                      visibleNotifications[index],
                      );
                    },
                  ),
          ),

        ],
      ),
    );
  }

  Widget _buildNotificationCard(
      EventNotification item) {

    final isEventDay =
        item.type == NotificationType.eventDay;

    final cardColor = item.isRead
        ? Colors.white
        : isEventDay
            ? AppColors.greenTint
            : AppColors.yellow;

    return Card(
      color: cardColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _markAsRead(item),

        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Icon(
                isEventDay
                    ? Icons.event_available
                    : Icons.access_time,
                color: AppColors.green,
                size: 28,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(item.message),

                    const SizedBox(height: 10),

                    Text(
                      DateFormat(
                        'd MMM yyyy, h:mm a',
                      ).format(item.sentAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),

              if (!item.isRead)
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: AppColors.green,
          ),

          SizedBox(height: 16),

          Text(
            'You are all caught up!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'No notifications to display.',
            style: TextStyle(
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
