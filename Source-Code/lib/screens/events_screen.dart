import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../services/event_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import 'add_event_screen.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.store});

  final EventStore store;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _filter = 'All';

  static const _filters = ['All', 'Upcoming', 'Birthdays', 'Anniversaries', 'Custom'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddEvent(BuildContext context) async {
    final created = await Navigator.of(context).push<EventItem>(
      MaterialPageRoute(builder: (_) => const AddEventScreen()),
    );
    if (created == null || !context.mounted) return;

    final saved = await widget.store.addEvent(created);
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

  List<EventItem> _applyFilters(List<EventItem> events) {
    final q = _query.trim().toLowerCase();
    return events.where((e) {
      final matchesFilter = switch (_filter) {
        'Upcoming' => e.daysUntil >= 0,
        'Birthdays' => e.occasionType == OccasionType.birthday,
        'Anniversaries' => e.occasionType == OccasionType.anniversary,
        'Custom' => e.occasionType == OccasionType.custom,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return e.name.toLowerCase().contains(q) ||
          e.relationship.toLowerCase().contains(q) ||
          e.displayOccasion.toLowerCase().contains(q) ||
          (e.notes?.toLowerCase().contains(q) ?? false);
    }).toList();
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
          listenable: widget.store,
          builder: (context, _) {
            final filtered = _applyFilters(widget.store.events);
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
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search by name, occasion, or notes',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close),
                          ),
                    filled: true,
                    fillColor: AppTheme.surfaceWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final f in _filters)
                      ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No saved events match your search or filter.'),
                    ),
                  )
                else
                  for (final event in filtered)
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
                          builder: (_) => EventDetailScreen(event: event, store: widget.store),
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
