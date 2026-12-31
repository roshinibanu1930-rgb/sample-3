import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../services/event_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import 'add_event_screen.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key, required this.store});

  final EventStore store;

  Future<void> _openAddEvent(BuildContext context) async {
    final created = await Navigator.of(context).push<EventItem>(
      MaterialPageRoute(builder: (_) => const AddEventScreen()),
    );
    if (created == null || !context.mounted) return;

    final saved = await store.addEvent(created);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? "Saved ${created.name}'s ${created.displayOccasion}!"
              : 'Could not save event. Please try again.',
        ),
        backgroundColor: saved ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEvent(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final events = store.events;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
              children: [
                Text(
                  'Events',
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Birthdays, anniversaries, and special dates',
                  style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                for (final event in events)
                  EventCard(
                    title: "${event.name}'s ${event.displayOccasion}",
                    dateLabel: event.dateLabel,
                    daysLeft: event.daysLeftLabel,
                    category: '${event.relationship} • ${event.displayOccasion}',
                    icon: switch (event.occasionType) {
                      OccasionType.birthday => Icons.cake_outlined,
                      OccasionType.anniversary => Icons.favorite_outline,
                      OccasionType.custom => Icons.celebration_outlined,
                    },
                    pastelColor: switch (event.occasionType) {
                      OccasionType.birthday => AppTheme.softPink,
                      OccasionType.anniversary => AppTheme.softLavender,
                      OccasionType.custom => AppTheme.softMint,
                    },
                    iconColor: switch (event.occasionType) {
                      OccasionType.birthday => const Color(0xFFD6457A),
                      OccasionType.anniversary => AppTheme.primaryPurple,
                      OccasionType.custom => const Color(0xFF1E8E68),
                    },
                    note: event.notes,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EventDetailScreen(event: event, store: store),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
