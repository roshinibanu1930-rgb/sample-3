import 'package:flutter_test/flutter_test.dart';

import 'package:eventecho/app.dart';

void main() {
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
}
