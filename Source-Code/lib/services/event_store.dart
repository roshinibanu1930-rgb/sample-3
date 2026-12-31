import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event_item.dart';
import 'notification_service.dart';

class EventStore extends ChangeNotifier {
  EventStore() {
    _events = List.of(_defaultEvents);
  }

  static const _storageKey = 'eventecho_events_v1';

  static final List<EventItem> _defaultEvents = [
    EventItem(
      name: 'Priya',
      relationship: 'Friend',
      occasionType: OccasionType.birthday,
      date: DateTime(2026, 12, 31),
      notes: 'Send a wish • Gift idea: Handwritten card + chocolates',
    ),
    EventItem(
      name: 'Maya',
      relationship: 'Family',
      occasionType: OccasionType.birthday,
      date: DateTime(2027, 1, 6),
      notes: 'Gift idea: Scented candle set',
    ),
    EventItem(
      name: 'Parents',
      relationship: 'Family',
      occasionType: OccasionType.anniversary,
      date: DateTime(2027, 1, 14),
      notes: 'Message template ready',
    ),
    EventItem(
      name: 'Arjun',
      relationship: 'Friend',
      occasionType: OccasionType.custom,
      customOccasion: 'Graduation',
      date: DateTime(2027, 1, 22),
      notes: 'Reminder set for 3 days before',
    ),
  ];

  late List<EventItem> _events;

  List<EventItem> get events {
    final sorted = List<EventItem>.of(_events);
    sorted.sort((a, b) => a.daysUntil.compareTo(b.daysUntil));
    return List.unmodifiable(sorted);
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      _events = decoded
          .map((e) => EventItem.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (_) {
      // Keep default events if local storage cannot be read.
    }
  }

  Future<bool> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_events.map((e) => e.toJson()).toList());
      return await prefs.setString(_storageKey, encoded);
    } catch (_) {
      return false;
    }
  }

  Future<bool> addEvent(EventItem item) async {
    _events.add(item);
    notifyListeners();
    final ok = await _persist();
    if (!ok) {
      _events.remove(item);
      notifyListeners();
    } else {
      await NotificationService.instance.syncAllReminders(
        events: _events,
        daysBefore: 3,
        enabled: true,
      );
    }
    return ok;
  }

  Future<bool> updateEvent(EventItem oldItem, EventItem newItem) async {
    final index = _events.indexOf(oldItem);
    if (index == -1) return false;
    _events[index] = newItem;
    notifyListeners();
    final ok = await _persist();
    if (!ok) {
      _events[index] = oldItem;
      notifyListeners();
    } else {
      NotificationService.instance.cancelForEvent(oldItem);
      await NotificationService.instance.syncAllReminders(
        events: _events,
        daysBefore: 3,
        enabled: true,
      );
    }
    return ok;
  }

  Future<bool> deleteEvent(EventItem item) async {
    final index = _events.indexOf(item);
    if (index == -1) return false;
    _events.removeAt(index);
    notifyListeners();
    final ok = await _persist();
    if (!ok) {
      _events.insert(index, item);
      notifyListeners();
    } else {
      NotificationService.instance.cancelForEvent(item);
    }
    return ok;
  }
}
