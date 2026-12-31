import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eventecho/app.dart';
import 'package:eventecho/models/event_item.dart';
import 'package:eventecho/services/event_store.dart';
import 'package:eventecho/services/notification_service.dart';
import 'package:eventecho/services/preferences_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App shell renders and switches all 5 tabs', (tester) async {
    await tester.pumpWidget(const EventechoApp(showSplash: false));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsWidgets);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Ideas'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.text('Select a date to see planned occasions'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Birthdays, anniversaries, and special dates'), findsOneWidget);

    await tester.tap(find.text('Ideas'));
    await tester.pumpAndSettle();
    expect(find.text('Built-in gift suggestions & message templates'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Default Reminder'), findsOneWidget);
  });

  testWidgets('Splash screen shows logo and tagline', (tester) async {
    await tester.pumpWidget(const EventechoApp());
    expect(find.text('EventEcho'), findsOneWidget);
    expect(find.text('Remember every special moment'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();
    expect(find.text("Today's Occasions"), findsOneWidget);
  });

  testWidgets('Events search filters list by name', (tester) async {
    await tester.pumpWidget(const EventechoApp(showSplash: false));
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Maya');
    await tester.pumpAndSettle();
    expect(find.text("Maya's Birthday"), findsOneWidget);
    expect(find.text("Arjun's Graduation"), findsNothing);
  });

  test('EventStore supports add, edit, delete, and persistence', () async {
    final store = EventStore();
    await store.load();
    final initialCount = store.events.length;

    final added = EventItem(
      name: 'Kiran',
      relationship: 'Friend',
      occasionType: OccasionType.birthday,
      date: DateTime(2027, 5, 10),
      notes: 'Loves books',
    );
    expect(await store.addEvent(added), isTrue);
    expect(store.events.length, initialCount + 1);

    final updated = EventItem(
      name: 'Kiran',
      relationship: 'Partner',
      occasionType: OccasionType.anniversary,
      date: DateTime(2027, 5, 12),
      notes: 'Dinner reservation',
    );
    expect(await store.updateEvent(added, updated), isTrue);
    expect(store.events.any((e) => e.notes == 'Dinner reservation'), isTrue);

    final reloaded = EventStore();
    await reloaded.load();
    expect(reloaded.events.length, initialCount + 1);

    expect(await store.deleteEvent(updated), isTrue);
    expect(store.events.length, initialCount);
  });

  test('PreferencesStore persists user settings', () async {
    final prefs = PreferencesStore();
    await prefs.load();
    expect(await prefs.setDefaultReminderDays(7), isTrue);
    expect(await prefs.setPreferredGiftCategory('Experiences'), isTrue);
    expect(await prefs.setPreferredMessageStyle('Heartfelt'), isTrue);
    expect(await prefs.setDisplayName('Roshini'), isTrue);

    final reloaded = PreferencesStore();
    await reloaded.load();
    expect(reloaded.defaultReminderDays, 7);
    expect(reloaded.preferredGiftCategory, 'Experiences');
    expect(reloaded.preferredMessageStyle, 'Heartfelt');
    expect(reloaded.displayName, 'Roshini');
  });

  test('NotificationService returns status gracefully off Android', () async {
    final msg = await NotificationService.instance.requestPermission();
    expect(msg, isNotEmpty);
  });
}
