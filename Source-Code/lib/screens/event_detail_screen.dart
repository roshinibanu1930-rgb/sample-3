import 'package:material_ui/material_ui.dart';

import '../models/event_item.dart';
import '../services/event_store.dart';
import '../theme/app_theme.dart';
import 'add_event_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.store,
  });

  final EventItem event;
  final EventStore store;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late EventItem _event;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<EventItem>(
      MaterialPageRoute(builder: (_) => AddEventScreen(initialEvent: _event)),
    );
    if (updated == null || !mounted) return;

    final ok = await widget.store.updateEvent(_event, updated);
    if (!mounted) return;
    if (ok) {
      setState(() => _event = updated);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? "Updated ${_event.name}'s ${_event.displayOccasion}!"
              : 'Could not update event. Please try again.',
        ),
        backgroundColor: ok ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Occasion?'),
        content: Text(
          "Are you sure you want to delete ${_event.name}'s ${_event.displayOccasion}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final ok = await widget.store.deleteEvent(_event);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? "Deleted ${_event.name}'s ${_event.displayOccasion}."
              : 'Could not delete event. Please try again.',
        ),
        backgroundColor: ok ? AppTheme.primaryPurple : Colors.red.shade700,
      ),
    );
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final pastel = switch (_event.occasionType) {
      OccasionType.birthday => AppTheme.softPink,
      OccasionType.anniversary => AppTheme.softLavender,
      OccasionType.custom => AppTheme.softMint,
    };
    final iconColor = switch (_event.occasionType) {
      OccasionType.birthday => const Color(0xFFD6457A),
      OccasionType.anniversary => AppTheme.primaryPurple,
      OccasionType.custom => const Color(0xFF1E8E68),
    };
    final icon = switch (_event.occasionType) {
      OccasionType.birthday => Icons.cake_outlined,
      OccasionType.anniversary => Icons.favorite_outline,
      OccasionType.custom => Icons.celebration_outlined,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(_event.name),
        backgroundColor: AppTheme.backgroundTint,
        actions: [
          IconButton(
            onPressed: _edit,
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _confirmDelete,
            tooltip: 'Delete',
            icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: pastel,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(icon, color: iconColor, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${_event.name}'s ${_event.displayOccasion}",
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_event.relationship} • ${_event.daysLeftLabel}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.calendar_today_outlined, color: iconColor),
                  title: const Text('Date'),
                  subtitle: Text('${_event.date.day}/${_event.date.month}/${_event.date.year}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.people_outline, color: iconColor),
                  title: const Text('Relationship'),
                  subtitle: Text(_event.relationship),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.notes_outlined, color: iconColor),
                  title: const Text('Notes'),
                  subtitle: Text(
                    (_event.notes?.isNotEmpty ?? false)
                        ? _event.notes!
                        : 'No notes added yet.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
