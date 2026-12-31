import 'package:material_ui/material_ui.dart';

import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/events_screen.dart';
import 'screens/ideas_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'services/event_store.dart';
import 'services/preferences_store.dart';
import 'theme/app_theme.dart';

class EventechoApp extends StatelessWidget {
  const EventechoApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventEcho',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: showSplash
          ? const SplashScreen(nextScreen: _EventEchoHomeShell())
          : const _EventEchoHomeShell(),
    );
  }
}

class _EventEchoHomeShell extends StatefulWidget {
  const _EventEchoHomeShell();

  @override
  State<_EventEchoHomeShell> createState() => _EventEchoHomeShellState();
}

class _EventEchoHomeShellState extends State<_EventEchoHomeShell> {
  final EventStore _store = EventStore();
  final PreferencesStore _prefs = PreferencesStore();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.load();
    _prefs.load();
  }

  @override
  void dispose() {
    _store.dispose();
    _prefs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        store: _store,
        onCalculate: () => setState(() => _selectedIndex = 2),
        onOpenCalendar: () => setState(() => _selectedIndex = 1),
        onOpenIdeas: () => setState(() => _selectedIndex = 3),
      ),
      CalendarScreen(store: _store),
      EventsScreen(store: _store),
      IdeasScreen(prefs: _prefs),
      ProfileScreen(prefs: _prefs, store: _store),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            selectedIcon: Icon(Icons.lightbulb),
            label: 'Ideas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
