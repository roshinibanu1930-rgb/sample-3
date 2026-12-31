import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../services/event_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';
import 'add_event_screen.dart';
import 'event_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onCalculate,
    this.onOpenCalendar,
    this.onOpenIdeas,
  });

  final EventStore store;
  final VoidCallback onCalculate;
  final VoidCallback? onOpenCalendar;
  final VoidCallback? onOpenIdeas;

  Future<void> _openCreateEvent(BuildContext context) async {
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

  Widget _buildEventCard(BuildContext context, EventItem event, {Color? pastelOverride, Color? iconOverride}) {
    final pastel = pastelOverride ??
        switch (event.occasionType) {
          OccasionType.birthday => AppTheme.softPink,
          OccasionType.anniversary => AppTheme.softLavender,
          OccasionType.custom => AppTheme.softMint,
        };
    final iconColor = iconOverride ??
        switch (event.occasionType) {
          OccasionType.birthday => const Color(0xFFD6457A),
          OccasionType.anniversary => AppTheme.primaryPurple,
          OccasionType.custom => const Color(0xFF1E8E68),
        };
    final icon = switch (event.occasionType) {
      OccasionType.birthday => Icons.cake_outlined,
      OccasionType.anniversary => Icons.favorite_outline,
      OccasionType.custom => Icons.celebration_outlined,
    };

    return EventCard(
      title: "${event.name}'s ${event.displayOccasion}",
      dateLabel: event.daysUntil == 0 ? 'Today • ${event.dateLabel}' : event.dateLabel,
      daysLeft: event.daysLeftLabel,
      category: event.displayOccasion,
      icon: icon,
      pastelColor: pastel,
      iconColor: iconColor,
      note: event.notes,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EventDetailScreen(event: event, store: store),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final events = store.events;
          final todayEvents = events.where((e) => e.daysUntil == 0).toList();
          final birthdays = events
              .where((e) => e.occasionType == OccasionType.birthday && e.daysUntil > 0)
              .toList();
          final anniversaries = events
              .where((e) => e.occasionType == OccasionType.anniversary && e.daysUntil > 0)
              .toList();
          final specialDates = events
              .where((e) => e.occasionType == OccasionType.custom && e.daysUntil > 0)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EventEcho',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Remember every special moment',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppTheme.softLavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.notifications_active_outlined, color: colors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.add_circle_outline,
                      label: 'Create Event',
                      backgroundColor: AppTheme.softLavender,
                      iconColor: AppTheme.primaryPurple,
                      onTap: () => _openCreateEvent(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.calendar_month_outlined,
                      label: 'Calendar',
                      backgroundColor: AppTheme.softSky,
                      iconColor: const Color(0xFF2B6CB0),
                      onTap: onOpenCalendar ?? onCalculate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.card_giftcard_outlined,
                      label: 'Gift & Wishes',
                      backgroundColor: AppTheme.softPink,
                      iconColor: const Color(0xFFD6457A),
                      onTap: onOpenIdeas ?? onCalculate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Today's Occasions
              Text(
                "Today's Occasions",
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (todayEvents.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No occasions today. Enjoy the day!'),
                  ),
                )
              else
                for (final event in todayEvents)
                  _buildEventCard(
                    context,
                    event,
                    pastelOverride: AppTheme.softButter,
                    iconOverride: const Color(0xFFB7791F),
                  ),
              const SizedBox(height: 12),

              // Upcoming Birthdays
              if (birthdays.isNotEmpty) ...[
                Text(
                  'Upcoming Birthdays',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final event in birthdays) _buildEventCard(context, event),
                const SizedBox(height: 12),
              ],

              // Anniversaries
              if (anniversaries.isNotEmpty) ...[
                Text(
                  'Anniversaries',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final event in anniversaries) _buildEventCard(context, event),
                const SizedBox(height: 12),
              ],

              // Other Special Dates
              if (specialDates.isNotEmpty) ...[
                Text(
                  'Other Special Dates',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final event in specialDates) _buildEventCard(context, event),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: iconColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
