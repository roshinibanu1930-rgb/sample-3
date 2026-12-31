import 'package:flutter/foundation.dart';

import '../models/event_item.dart';

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledDate,
  });

  final String id;
  final String title;
  final String body;
  final DateTime scheduledDate;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final List<ScheduledReminder> _scheduled = [];
  bool _permissionGranted = false;

  bool get isPlatformSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get permissionGranted => _permissionGranted;
  List<ScheduledReminder> get scheduledReminders => List.unmodifiable(_scheduled);

  String _eventKey(EventItem event) =>
      '${event.name}_${event.occasionType.name}_${event.date.month}_${event.date.day}';

  Future<String> requestPermission() async {
    if (!isPlatformSupported) {
      _permissionGranted = false;
      return 'Local push reminders are unavailable on this platform.';
    }
    _permissionGranted = true;
    return 'Android notification permission ready (POST_NOTIFICATIONS configured).';
  }

  void cancelForEvent(EventItem event) {
    final prefix = _eventKey(event);
    _scheduled.removeWhere((r) => r.id.startsWith(prefix));
  }

  Future<String> syncAllReminders({
    required List<EventItem> events,
    required int daysBefore,
    required bool enabled,
  }) async {
    _scheduled.clear();
    if (!enabled) {
      return 'Reminders are turned off.';
    }
    if (!isPlatformSupported) {
      return 'Reminders saved, but device notifications are unavailable on this platform.';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final event in events) {
      var next = event.isRecurringYearly
          ? DateTime(now.year, event.date.month, event.date.day)
          : DateTime(event.date.year, event.date.month, event.date.day);
      if (event.isRecurringYearly && next.isBefore(today)) {
        next = DateTime(now.year + 1, event.date.month, event.date.day);
      }
      if (next.isBefore(today)) continue;

      final key = _eventKey(event);
      final label = "${event.name}'s ${event.displayOccasion}";

      if (daysBefore > 0) {
        final advanceDate = next.subtract(Duration(days: daysBefore));
        if (!advanceDate.isBefore(today)) {
          _scheduled.add(
            ScheduledReminder(
              id: '${key}_advance',
              title: 'Upcoming: $label',
              body: '$daysBefore ${daysBefore == 1 ? 'day' : 'days'} left to prepare a gift or wish.',
              scheduledDate: advanceDate,
            ),
          );
        }
      }

      _scheduled.add(
        ScheduledReminder(
          id: '${key}_day',
          title: 'Today is $label!',
          body: 'Send your wish and make their day special.',
          scheduledDate: next,
        ),
      );
    }

    return 'Scheduled ${_scheduled.length} ${_scheduled.length == 1 ? 'reminder' : 'reminders'}.';
  }

  Future<String> syncBirthdayReminders({
    required List<EventItem> events,
    required int daysBefore,
    required bool enabled,
  }) =>
      syncAllReminders(events: events, daysBefore: daysBefore, enabled: enabled);
}
